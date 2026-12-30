# API 接口测试文档

本目录提供课程设计的接口契约文件：

- [`openapi.yaml`](./openapi.yaml)：OpenAPI 3.0 规范，可导入 [Swagger Editor](https://editor.swagger.io/) 或 Apifox/Postman 查看。
- 更贴近当前实现的中文说明：[`../设计/接口清单.md`](../设计/接口清单.md)。

## 1. 基础信息

- 后端工程：`src/backend`
- 实际 Controller 包名：`com.dm.controller`（不是评审示例中的 `com.dm.study.controller`）
- WAR 上下文：`/dm-study`
- Servlet 映射：`/api/*`
- 本地直连地址：`http://localhost:8081/dm-study/api`
- 前端开发代理：`http://localhost:8080/api` → `http://localhost:8081/dm-study`
- 认证方式：登录成功后由服务端写入 `JSESSIONID` Cookie，后续请求自动携带。

## 2. 推荐测试顺序

1. `POST /user/login`，使用 `student/123456` 或 `admin/123456`。
2. `GET /user/info`，确认当前 Session 用户。
3. `GET /question/list`，获取题目。
4. `POST /wrong`，把题目加入错题本。
5. `GET /wrong/list`，确认错题已生成。
6. `GET /analysis/overview`、`/bySubject`、`/byType`、`/byKnowledge`、`/report`，检查统计和建议。
7. `PUT /wrong/{id}` 标记掌握，再调用分析接口确认掌握率变化。
8. `DELETE /wrong/{id}` 删除错题。
9. 管理员账号可测试题目新增、修改、删除；学生账号访问管理接口应返回业务错误或权限拒绝。

## 3. curl 示例

Windows PowerShell 可先登录并保存 Cookie：

```powershell
curl.exe -c cookies.txt -X POST "http://localhost:8081/dm-study/api/user/login" `
  -H "Content-Type: application/json" `
  -d '{\"username\":\"student\",\"password\":\"123456\"}'

curl.exe -b cookies.txt "http://localhost:8081/dm-study/api/analysis/report"
```

加入错题：

```powershell
curl.exe -b cookies.txt -X POST "http://localhost:8081/dm-study/api/wrong" `
  -H "Content-Type: application/json" `
  -d '{\"questionId\":1,\"userAnswer\":\"D\",\"wrongReason\":\"混淆概念\",\"mastered\":0}'
```

## 4. 与代码一致性说明

当前接口以 `src/backend/src/main/java/com/dm/controller/` 下的方法签名为准：

- `UserController`：`/user/login`、`/user/register`、`/user/logout`、`/user/info`。
- `QuestionController`：`/question/list`、`/question/{id}`、`/question/subjects`、`POST/PUT/DELETE /question`。
- `WrongQuestionController`：`/wrong/list`、`/wrong/{id}`、`POST/PUT/DELETE /wrong`。
- `AnalysisController`：`/analysis/overview`、`/bySubject`、`/byType`、`/byKnowledge`、`/report`。

错题统计没有单独的 `/wrong/statistics` 路径，统计能力由 `/analysis/*` 提供；`AnalysisController` 已实际实现，并非只有文档声明。

## 5. 未引入在线 Swagger UI 的原因

当前后端使用 Spring 5.3.18、JDK 8 和传统 WAR 部署。为避免额外依赖和运行时冲突，本版本先提供静态 OpenAPI 3.0 文件与 curl 测试脚本；后续若需要项目内直接访问 Swagger UI，可再引入与 Spring 5/JDK 8 兼容的 springdoc 1.7.x 并补充启动配置。
