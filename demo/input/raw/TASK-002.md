# TASK-002 — 错误率波动日志

> 场景：支付服务错误率飙升至 12.5%，连接池耗尽，但用户服务正常

```
[2026-05-10 15:00:00] INFO  monitoring-agent | Starting hourly health check
[2026-05-10 15:00:05] WARN  monitoring-agent | service-payment: error_rate=12.5% (threshold=5%)
[2026-05-10 15:00:10] ERROR monitoring-agent | service-payment: 3 consecutive failures on /api/pay/submit
[2026-05-10 15:00:12] WARN  monitoring-agent | service-payment: response_time_p99=4500ms (baseline=800ms)
[2026-05-10 15:00:15] INFO  monitoring-agent | service-user: all metrics normal
[2026-05-10 15:00:20] ERROR monitoring-agent | service-payment: connection pool exhausted (50/50)
```
