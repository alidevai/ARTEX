# syntax=docker/dockerfile:1
#
# 多阶段构建：直接从本仓库源码编译前端与 Go 后端。
# 不再依赖已删除的 autumn27/artex 镜像或本地预编译二进制。
#
#   docker compose up -d --build
#
# 阶段 1：Node 构建 Next.js 静态导出（web/out）
# 阶段 2：Go 编译内嵌前端的 Linux 单二进制（dist/<arch> 不再需要预先准备）
# 阶段 3：运行时镜像：只装常用工具，放入编译好的二进制

FROM node:20-bookworm-slim AS web-build
ENV NEXT_TELEMETRY_DISABLED=1
WORKDIR /src/web
COPY web/package.json web/package-lock.json ./
# 跳过 husky 等安装生命周期脚本；构建上下文里没有 .git
RUN npm ci --ignore-scripts
COPY web/ ./
RUN npm run build:static

FROM golang:1.26-bookworm AS go-build
ARG TARGETARCH
ARG ARTEX_VERSION=v0.3.15
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
COPY --from=web-build /src/web/out ./server/webui/dist
RUN CGO_ENABLED=0 GOOS=linux GOARCH="${TARGETARCH:-$(go env GOARCH)}" \
    go build -tags embedui -trimpath \
      -ldflags "-s -w -X main.version=${ARTEX_VERSION}" \
      -o /out/artex ./cmd/artex

FROM python:3.12-slim-bookworm
# 常用工具：ripgrep / curl / vim，加一批 recon 常备件（按需增删）。
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates ripgrep curl wget vim git jq unzip \
      dnsutils iputils-ping netcat-openbsd inetutils-telnet whois nmap \
      libatomic1 \
    && rm -rf /var/lib/apt/lists/*
# Node 20 运行时直接从官方 node 镜像复制，不在构建期执行 curl | bash 这类远程安装脚本。
# COPY 会把符号链接展开成普通文件，所以 npm/npx 的软链要在容器里重新创建，
# 否则 /usr/local/bin/npm 里的相对 require('../lib/cli.js') 会找不到模块。
COPY --from=web-build /usr/local/bin/node /usr/local/bin/node
COPY --from=web-build /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -sf ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -sf ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx
# 预装 Playwright MCP 与 CLI（全局），运行时不再 npx 联网下载。
# @playwright/mcp：browser MCP 直接 `npx @playwright/mcp`（已全局装好，无需 -y/@latest）。
# @playwright/cli：提供 playwright-cli，装完顺带 --help 验证可执行。
# 再装 playwright（提供浏览器管理），装完用 --with-deps 预置 chromium 及其系统依赖，
# 这样容器内 MCP/CLI 首次启动即可用，不再联网下载浏览器。
RUN npm install -g @playwright/mcp@latest @playwright/cli@latest playwright@latest \
    && playwright-cli --help \
    && playwright install --with-deps chromium \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app
# 由 go-build 阶段编译出的对应架构二进制
COPY --from=go-build /out/artex /app/artex
# 守护启动脚本：进程退出后按退出码决定是否重新拉起，页面一键更新靠它完成换装。
# 它同时负责把 SIGTERM 转发给 artex —— docker stop 只把信号发给 PID 1，
# 不转发的话 artex 收不到、做不了优雅关闭，10 秒后被 SIGKILL 硬杀。
COPY start.sh /app/start.sh
RUN chmod +x /app/artex /app/start.sh
COPY skills/ /app/skills/
# data/（SQLite + jwt.key）持久化点
VOLUME ["/app/data"]
EXPOSE 8787 8788
ENTRYPOINT ["/app/start.sh"]
CMD ["-addr", ":8787", "-proxy", ":8788"]
