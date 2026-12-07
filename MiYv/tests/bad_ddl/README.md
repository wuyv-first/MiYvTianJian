# bad_ddl 反向样本清单

本目录为 check-ddl.sh 第 5 步反向自测样本，共 6 个数据库样本 + 1 个无 BASELINE 标记样本。

| 文件 | 校验目标 | 门禁判据 |
|---|---|---|
| 01_missing_created.sql | 缺 created_time | 第4步结构体检「缺created_time」拦截 |
| 02_bad_prefix.sql | 未使用 t_ 前缀 | 表名前缀检查拦截 |
| 03_tinyint_deleted.sql | deleted 为 TINYINT | 第4步「deleted类型错误」拦截 |
| 04_datetime_no_ms.sql | DATETIME 无毫秒 | 第4步「时间精度不符」拦截 |
| 05_dup_table.sql | 重复建表 | ERROR 1050 拦截 |
| 06_no_baseline_marker.sql | 无 BASELINE 标记（分段样本） | 第0步抽段逻辑得到空基线，必须 FAIL |
| 07_missing_updated.sql | 缺 updated_time | 第4步结构体检「缺updated_time」拦截（表名不在豁免列表） |

第 5 步对 01~05、07 六个数据库样本逐一灌库并断言被正确拦截；06 单独校验抽段逻辑得到空基线。