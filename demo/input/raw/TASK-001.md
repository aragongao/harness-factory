# TASK-001 — API 超时日志

> 场景：API 网关对批量用户查询接口超时，重试全部失败后返回部分结果

```
[2026-05-10 14:32:11] WARN  api-gateway-03 | GET /api/users/batch timeout after 5000ms
[2026-05-10 14:32:12] INFO  api-gateway-03 | Retry attempt 1/3 for GET /api/users/batch
[2026-05-10 14:32:15] INFO  api-gateway-03 | Retry attempt 2/3 for GET /api/users/batch
[2026-05-10 14:32:18] ERROR api-gateway-03 | All retries exhausted for GET /api/users/batch
[2026-05-10 14:32:18] WARN  api-gateway-03 | Returning partial result (80% data retrieved)
```
