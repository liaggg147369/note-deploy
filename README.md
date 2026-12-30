# note-deploy · Docker Compose 一键编排

四个容器组成完整生产态链路：`nginx`（前端 + 同源反代）→ `server`（Spring Boot）→ `mysql` + `redis`。

```
浏览器 ──8088──> nginx 容器 ──/api/──> server 容器(8080) ──> mysql 容器 / redis 容器
```

## 前置条件

1. 已安装 Docker Desktop 并启动（Windows 需启用 WSL2 后端）。
2. **先停掉本机占用 8080 / 8088 的服务**：IDEA 停掉 `NoteServerApplication`；若 T1 的 Nginx 仍在运行，执行 `nginx.exe -s stop`。本机 MySQL 3306 不用停（容器 MySQL 不映射宿主机端口）。

## 启动步骤

1. 复制环境变量模板并填写：
   ```bash
   cp .env.example .env
   ```
   编辑 `.env`，至少改掉 `DB_ROOT_PASSWORD` 和 `DB_PASSWORD`（这是容器 MySQL 的独立密码，可与本机 MySQL 不同）。`.env` 已被 `.gitignore` 忽略，不会提交到 GitHub。
2. 构建镜像并启动全部容器：
   ```bash
   docker compose up -d --build
   ```
   首次构建会下载基础镜像和 Maven/npm 依赖，约需几分钟。
3. 查看状态：
   ```bash
   docker compose ps
   ```
   四个服务都显示 `Up`（mysql 显示 `healthy`）即为成功。

## 验收

- 浏览器打开 <http://localhost:8088> → 登录 `demo / 123456` → 列表、新增、搜索、删除均正常。
- <http://localhost:8088/swagger-ui/index.html> → 接口文档可访问。
- 容器日志：`docker compose logs -f server`（Ctrl+C 退出）。

## HTTPS 入口（本机自签证书练手）

`certs/` 目录放证书（已加入 `.gitignore`，不提交），nginx 容器把它只读挂载到 `/etc/nginx/certs`，并新增 443 端口映射到宿主机 **8443**：

- 访问 <https://localhost:8443>：浏览器提示「不安全」是因为自签证书不在信任列表，点「高级 → 继续前往」即可正常使用。
- 重新生成自签证书（含 SAN=localhost）：
  ```bash
  openssl req -x509 -newkey rsa:2048 -nodes -keyout certs/localhost.key -out certs/localhost.crt -days 365 \
    -subj "/CN=localhost" -addext "subjectAltName=DNS:localhost,IP:127.0.0.1"
  docker compose restart nginx
  ```
- 上公网换成正式证书时：把证书改名为 `certs/server.crt` / `certs/server.key`，改 `note-web/nginx.conf` 里的路径与 `server_name`，再 `docker compose up -d --build nginx`。完整上线步骤见 `docs/阶段四-部署上线指南.md`。

## 常用命令

| 命令 | 作用 |
| --- | --- |
| `docker compose up -d --build` | 改过代码后重新构建并启动 |
| `docker compose ps` | 查看容器状态 |
| `docker compose logs -f server` | 跟踪后端日志 |
| `docker compose restart server` | 只重启后端 |
| `docker compose down` | 停止并删除容器（**数据卷保留**） |
| `docker compose down -v` | 停止并删除容器和数据卷（**会清空容器内数据库**） |

## 与开发态的差别

| 项 | 开发态 | 容器态（本目录） |
| --- | --- | --- |
| 前端 | Vite 5173 提供热更新 | Nginx 80 端口托管 `dist`，映射到宿主机 8088 |
| 后端 | IDEA 8080 | 容器 8080，映射到宿主机 8080 |
| 数据库 | 本机 MySQL 3306 | 独立容器 MySQL，数据存 `mysql-data` 卷 |
| 服务间地址 | `localhost:8080` | 容器网络内用服务名 `server:8080`、`mysql:3306` |
