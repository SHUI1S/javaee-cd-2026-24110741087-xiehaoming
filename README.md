# AI 学习助手与错题分析系统

| 项目 | 内容 |
| --- | --- |
| 课程设计题目 | AI 学习助手与错题分析系统（`dm-study`） |
| 课程 | JavaEE 企业级开发（CD 班） |
| 仓库名 | `javaee-cd-2026-24110741087-xiehaoming` |
| 学号 | 24110741087 |
| 姓名 | 解浩明 |
| 远程仓库 | https://github.com/SHUI1S/javaee-cd-2026-24110741087-xiehaoming |
| 文档版本 | V1.0 |
| 更新日期 | 2026-12-28 |

> 完整实验报告位于 [`reports/`](reports/)；部署细节见 [`DEPLOY.md`](DEPLOY.md)；交付检查记录见 [`CHECKLIST.md`](CHECKLIST.md)。

## AI 工具使用声明

本项目在需求梳理、目录整理、代码生成、缺陷修复、SQL 脚本优化、部署排查和文档编写过程中使用了豆包 AI 编程助手。AI 生成的代码、SQL 和文档均经过人工审查、本机构建、数据库初始化和浏览器联调验证；密码哈希、Session 鉴权、错题归属校验、管理员权限等关键逻辑由本人确认。

AI 工具的具体使用阶段、典型提示、输出处理、人工验证和遗留问题记录在 [`AI_LOG.md`](AI_LOG.md)。

## 一、项目简介

本系统是一个基于 **SSM + Vue** 前后端分离架构的 AI 学习助手与错题分析系统，面向学生和管理员，提供题库检索、错题收集、掌握状态管理、错题统计、薄弱知识点分析和学习建议生成等功能。

| 模块 | 功能说明 |
| --- | --- |
| 用户登录/注册 | Session 登录态、注册校验、密码加盐哈希、退出登录、学生/管理员角色 |
| 题库管理 | 题目查询、学科/题型/关键词筛选、详情查看、管理员新增/修改/删除、删除前引用校验 |
| 错题本 | 从题库加入错题、记录错选答案和错误原因、筛选、标记掌握、删除、重复加入拦截和归属校验 |
| 错题分析 | 总数/已掌握/未掌握/掌握率、学科分布、题型分布、知识点 TOP5、规则化学习建议 |
| 前端页面 | 登录注册、题库管理、错题本、错题分析、路由守卫、401 统一处理 |

> 当前“AI 学习建议”由统计规则生成，未接入外部大模型 API；不包含自然语言问答、自动判题或模型训练功能。

## 二、技术栈

### 后端

- JavaEE 8（`javax.*`）、Spring 5.3.18、SpringMVC、MyBatis 3.5.9
- JDK 1.8、Maven 3.8+、Tomcat 9.0.x
- MySQL 8.0、Druid 1.2.8、MySQL Connector/J 8.0.28
- Jackson、Logback、Servlet API 4.0.1

### 前端

- Vue 2.6、Vue Router 3.5、Element UI 2.15
- Axios 0.26、ECharts 5.3
- Vue CLI 5、Node.js 14+（本机使用 Node 22 验证）

## 三、标准目录结构

```text
javaee-cd-2026-24110741087-xiehaoming/
├── README.md                         # 项目说明、运行步骤、数据库初始化、AI 声明
├── AI_LOG.md                         # AI 工具使用日志
├── .gitignore
├── db/                               # 数据库脚本
│   ├── README.md                     # 执行顺序说明
│   ├── schema.sql                    # 建库、建表、外键脚本
│   └── data.sql                      # 测试账号、题目和错题初始化数据
├── docs/
│   ├── 需求/
│   │   └── 需求规格说明书.md
│   ├── 设计/
│   │   ├── 架构设计说明书.md
│   │   ├── 数据库设计说明书.md
│   │   ├── 接口清单.md
│   │   └── 组件交互时序图.md
│   ├── api/
│   │   ├── README.md                # 接口测试说明与 curl 示例
│   │   └── openapi.yaml             # OpenAPI 3.0 接口契约
│   ├── 提交记录核查说明.md
│   └── screenshots/                  # 页面走查截图
├── src/
│   ├── backend/                      # SSM 后端 Maven 工程
│   │   ├── pom.xml
│   │   └── src/main/
│   │       ├── java/com/dm/
│   │       └── resources/
│   └── frontend/                     # Vue 前端工程
│       ├── package.json
│       ├── vue.config.js
│       ├── public/
│       └── src/
├── reports/                          # 实验一至实验八报告
├── DEPLOY.md
└── CHECKLIST.md
```

## 四、数据库初始化

数据库名为 `dm_study`，字符集为 `utf8mb4`。

### 方式一：命令行执行

```bash
mysql -u root -p < db/schema.sql
mysql -u root -p < db/data.sql
```

### 方式二：图形化客户端

在 Navicat、DBeaver 或 MySQL Workbench 中依次执行：

1. `db/schema.sql`：创建数据库、三张表和外键。
2. `db/data.sql`：写入测试账号、题目和错题数据。

`schema.sql` 会临时关闭外键检查并按子表到父表顺序删表，可重复执行；重复导入数据前建议重新执行 `schema.sql`。

初始化完成后包含：

- 2 个用户；
- 10 道题目；
- 5 条错题记录。

测试账号：

| 用户名 | 密码 | 角色 |
| --- | --- | --- |
| `student` | `123456` | 学生 |
| `admin` | `123456` | 管理员 |

## 五、运行步骤

### 1. 启动后端

确认 MySQL 已启动，并按本机环境修改：

```text
src/backend/src/main/resources/jdbc.properties
```

然后使用 JDK 8 构建：

```bash
cd src/backend
mvn clean package -DskipTests
```

将生成的 `target/dm-study.war` 部署到 Tomcat 9。推荐 Tomcat 端口为 `8081`，应用上下文为 `/dm-study`，后端地址为：

```text
http://localhost:8081/dm-study
```

### 2. 启动前端

```bash
cd src/frontend
npm install
npm run serve
```

前端默认运行在：

```text
http://localhost:8080
```

开发服务器会把 `/api` 请求代理到 `http://localhost:8081/dm-study`，并处理 Session Cookie 路径和 Domain 重写。

### 3. 登录验证

- 学生：`student / 123456`
- 管理员：`admin / 123456`

学生可以查询题库、加入错题、管理本人错题和查看分析；管理员额外拥有题库新增、修改、删除权限。

## 六、核心接口概览

| 模块 | 接口 |
| --- | --- |
| 用户 | `POST /api/user/login`、`POST /api/user/register`、`POST /api/user/logout`、`GET /api/user/info` |
| 题库 | `GET /api/question/list`、`GET /api/question/{id}`、`GET /api/question/subjects`、`POST/PUT/DELETE /api/question` |
| 错题 | `GET /api/wrong/list`、`GET /api/wrong/{id}`、`POST /api/wrong`、`PUT/DELETE /api/wrong/{id}` |
| 分析 | `GET /api/analysis/overview`、`/bySubject`、`/byType`、`/byKnowledge`、`/report` |

完整路径、参数、权限和响应示例见 [`docs/设计/接口清单.md`](docs/设计/接口清单.md)。

## 七、项目文档

| 文档 | 路径 |
| --- | --- |
| 需求规格说明书 | [`docs/需求/需求规格说明书.md`](docs/需求/需求规格说明书.md) |
| 架构设计说明书 | [`docs/设计/架构设计说明书.md`](docs/设计/架构设计说明书.md) |
| 组件交互时序图 | [`docs/设计/组件交互时序图.md`](docs/设计/组件交互时序图.md) |
| 数据库设计说明书 | [`docs/设计/数据库设计说明书.md`](docs/设计/数据库设计说明书.md) |
| 接口清单 | [`docs/设计/接口清单.md`](docs/设计/接口清单.md) |
| OpenAPI 接口契约 | [`docs/api/openapi.yaml`](docs/api/openapi.yaml) |
| 接口测试说明 | [`docs/api/README.md`](docs/api/README.md) |
| 提交记录核查说明 | [`docs/提交记录核查说明.md`](docs/提交记录核查说明.md) |
| AI 使用日志 | [`AI_LOG.md`](AI_LOG.md) |
| 开发规范与提交说明 | [`docs/开发规范与提交说明.md`](docs/开发规范与提交说明.md) |
| 部署复现说明 | [`DEPLOY.md`](DEPLOY.md) |
| 交付检查清单 | [`CHECKLIST.md`](CHECKLIST.md) |
| 实验报告 | [`reports/`](reports/) |

## 八、验证状态

- 后端使用 JDK 8 和 Maven 打包成功，产物为 `dm-study.war`。
- 前端依赖安装和生产构建通过。
- 已完成登录、题库、错题本、错题分析页面联调。
- 已验证登录态、错题去重、错题归属校验、管理员权限、题库引用删除保护和 401 跳转。
- 页面截图位于 `docs/screenshots/`。

## 九、已知限制

1. 当前学习建议为规则统计，未接入外部大模型。
2. 错题去重主要由 Service 层校验，高并发下建议增加 `(user_id, question_id)` 唯一索引。
3. `jdbc.properties` 仍含本地演示密码，生产环境应通过环境变量或外部配置注入。
4. 暂不支持题目图片、公式、附件、批量导入和学习报告导出。
