# TASK-003 — 部署故障日志

> 场景：Canary 部署后内存暴涨导致 OOMKill，自动回滚成功

```
[2026-05-10 16:00:00] INFO  deploy-bot v2.3.1 | Starting canary deployment to 10% traffic
[2026-05-10 16:01:30] INFO  deploy-bot v2.3.1 | Canary instances healthy (3/3)
[2026-05-10 16:05:00] WARN  deploy-bot v2.3.1 | Memory usage spike detected: 2.1GB → 3.8GB (+81%)
[2026-05-10 16:05:30] ERROR deploy-bot v2.3.1 | OOMKilled: instance canary-02 restarted
[2026-05-10 16:06:00] INFO  deploy-bot v2.3.1 | Auto-rollback triggered: canary → stable v2.3.0
[2026-05-10 16:06:30] INFO  deploy-bot v2.3.1 | Rollback complete. All instances stable.
[2026-05-10 16:07:00] WARN  deploy-bot v2.3.1 | Deployment aborted. Investigation needed.
```
