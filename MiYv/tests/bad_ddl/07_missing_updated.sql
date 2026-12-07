-- 故意缺 updated_time 的样本：门禁第4步结构体检应输出「缺updated_time」并拦截
-- 表名不在豁免列表（t_chat_message/t_product_comment_like/t_drainage_record/t_notify_log）内
CREATE TABLE `t_bad_no_updated` (
  `id` BIGINT UNSIGNED NOT NULL,
  `created_time` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;