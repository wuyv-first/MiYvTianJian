-- 蜜语甜间 数据库基线（最终态）
-- MySQL 8.0.36 / InnoDB / utf8mb4 / utf8mb4_0900_ai_ci
-- 约定：表名统一 t_ 前缀；主键雪花，无自增；时间 DATETIME(3)；金额 DECIMAL；
--       逻辑删除使用 BIGINT，未删为 0、已删为本行 id（保证唯一键可复用）
--       分片：MVP 单库单表，user_id 为预留分片键，订单号保留基因位
-- 结构：第1段 建库基线（28表，可整段执行）；第2段 关键DML（含MyBatis占位符，禁止source）
--       MVP 未上线、无存量库，故不设升级脚本；上线后从 V1 基线重起 Flyway 版本链

-- >>> BASELINE 以下为建库基线，新环境执行本段（到 BASELINE END 为止）
CREATE TABLE `t_user` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '用户ID，雪花算法',
  `phone_hash`     CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT '手机号HMAC-SHA256摘要，等值查询与唯一约束',
  `phone_cipher`   VARBINARY(256) NOT NULL                 COMMENT '手机号密文，AES-GCM',
  `phone_mask`     VARCHAR(20)    NOT NULL DEFAULT ''      COMMENT '脱敏手机号 138****8000，仅展示',
  `wechat_openid`  VARCHAR(64)    DEFAULT NULL             COMMENT '微信标识，未绑定存NULL',
  `nickname`       VARCHAR(50)    NOT NULL DEFAULT ''      COMMENT '昵称',
  `avatar`         VARCHAR(255)   NOT NULL DEFAULT ''      COMMENT '头像地址',
  `sweet_pref`     VARCHAR(20)    NOT NULL DEFAULT ''      COMMENT '默认甜度',
  `ice_pref`       VARCHAR(20)    NOT NULL DEFAULT ''      COMMENT '默认冰度',
  `save_chat`      TINYINT        NOT NULL DEFAULT 1       COMMENT '是否保存对话 1是 0否',
  `status`         TINYINT        NOT NULL DEFAULT 1       COMMENT '1正常 2禁用 3注销中',
  `version`        INT UNSIGNED   NOT NULL DEFAULT 0       COMMENT '乐观锁版本',
  `deleted`        BIGINT UNSIGNED NOT NULL DEFAULT 0      COMMENT '逻辑删除 0未删，已删时为本行id',
  `created_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_phone_hash_del` (`phone_hash`, `deleted`),
  UNIQUE KEY `uk_openid_del` (`wechat_openid`, `deleted`),
  KEY `idx_status_updated` (`status`, `updated_time`),
  CONSTRAINT `ck_openid_not_blank` CHECK (`wechat_openid` IS NULL OR `wechat_openid` <> '')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '用户表';

CREATE TABLE `t_shop` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '门店ID，雪花算法',
  `name`           VARCHAR(100)   NOT NULL                 COMMENT '门店名称',
  `address`        VARCHAR(255)   NOT NULL DEFAULT ''      COMMENT '门店地址',
  `longitude`      DECIMAL(10,7)  DEFAULT NULL             COMMENT '经度',
  `latitude`       DECIMAL(10,7)  DEFAULT NULL             COMMENT '纬度',
  `business_hours` VARCHAR(100)   NOT NULL DEFAULT ''      COMMENT '营业时间',
  `status`         TINYINT        NOT NULL DEFAULT 1       COMMENT '0停业 1营业',
  `deleted`        BIGINT UNSIGNED NOT NULL DEFAULT 0      COMMENT '逻辑删除 0未删，已删时为本行id',
  `created_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_status_deleted` (`status`, `deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '门店表';

CREATE TABLE `t_merchant_user` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '商家账号ID，雪花算法',
  `shop_id`        BIGINT UNSIGNED NOT NULL                COMMENT '所属门店，行级隔离依据',
  `username`       VARCHAR(50)    NOT NULL                 COMMENT '登录账号',
  `password_hash`  VARCHAR(100)   NOT NULL                 COMMENT 'BCrypt密文',
  `real_name`      VARCHAR(50)    NOT NULL DEFAULT ''      COMMENT '姓名',
  `role`           VARCHAR(20)    NOT NULL DEFAULT 'STAFF' COMMENT 'OWNER/MANAGER/STAFF',
  `status`         TINYINT        NOT NULL DEFAULT 1       COMMENT '1正常 2禁用',
  `last_login_time` DATETIME(3)   DEFAULT NULL             COMMENT '最后登录时间',
  `deleted`        BIGINT UNSIGNED NOT NULL DEFAULT 0      COMMENT '逻辑删除 0未删，已删时为本行id',
  `created_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_username_del` (`username`, `deleted`),
  KEY `idx_shop_status` (`shop_id`, `status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '商家账号表';

CREATE TABLE `t_category` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '分类ID，雪花算法',
  `shop_id`        BIGINT UNSIGNED NOT NULL                COMMENT '所属门店',
  `name`           VARCHAR(50)    NOT NULL                 COMMENT '分类名称',
  `sort_no`        INT            NOT NULL DEFAULT 0       COMMENT '排序值，越小越前',
  `status`         TINYINT        NOT NULL DEFAULT 1       COMMENT '1启用 0停用',
  `deleted`        BIGINT UNSIGNED NOT NULL DEFAULT 0      COMMENT '逻辑删除 0未删，已删时为本行id',
  `created_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_shop_name_del` (`shop_id`, `name`, `deleted`),
  KEY `idx_shop_sort` (`shop_id`, `deleted`, `sort_no`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '商品分类表';

CREATE TABLE `t_product` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '商品ID，雪花算法',
  `shop_id`        BIGINT UNSIGNED NOT NULL                COMMENT '所属门店，行级隔离依据',
  `category_id`    BIGINT UNSIGNED NOT NULL                COMMENT '分类ID',
  `name`           VARCHAR(100)   NOT NULL                 COMMENT '商品名称',
  `image`          VARCHAR(255)   NOT NULL DEFAULT ''      COMMENT '主图地址',
  `description`    VARCHAR(500)   NOT NULL DEFAULT ''      COMMENT '商品描述',
  `healing_desc`   VARCHAR(200)   NOT NULL DEFAULT ''      COMMENT '治愈短句，卡片展示',
  `price`          DECIMAL(10,2)  NOT NULL                 COMMENT '售价，禁浮点',
  `stock`          INT            NOT NULL DEFAULT 0       COMMENT '可售库存，DB为唯一真相',
  `sold_count`     INT UNSIGNED   NOT NULL DEFAULT 0       COMMENT '累计支付销量，仅支付成功时增加',
  `score_avg`      DECIMAL(3,2)   NOT NULL DEFAULT 0.00    COMMENT '评分均值，异步汇总',
  `spec_options`   JSON           DEFAULT NULL             COMMENT '规格可选项，不影响库存与价格',
  `emotion_tags`   VARCHAR(200)   NOT NULL DEFAULT ''      COMMENT '适配心情标签，逗号分隔，冗余展示，推荐走t_product_emotion',
  `status`         TINYINT        NOT NULL DEFAULT 1       COMMENT '1上架 0下架',
  `version`        INT UNSIGNED   NOT NULL DEFAULT 0       COMMENT '版本号，仅编辑与状态使用；库存走条件更新，实体禁用@Version',
  `deleted`        BIGINT UNSIGNED NOT NULL DEFAULT 0      COMMENT '逻辑删除 0未删，已删时为本行id',
  `created_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_shop_status_id` (`shop_id`, `status`, `deleted`, `id`),
  KEY `idx_cat_status_id` (`category_id`, `status`, `deleted`, `id`),
  CONSTRAINT `ck_stock_non_negative` CHECK (`stock` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '商品表';

CREATE TABLE `t_product_comment` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '评价ID，雪花算法',
  `order_item_id`  BIGINT UNSIGNED NOT NULL                COMMENT '订单明细ID，一条明细仅可评价一次',
  `order_id`       BIGINT UNSIGNED NOT NULL                COMMENT '订单ID',
  `user_id`        BIGINT UNSIGNED NOT NULL                COMMENT '用户ID，预留分片键',
  `product_id`     BIGINT UNSIGNED NOT NULL                COMMENT '商品ID',
  `shop_id`        BIGINT UNSIGNED NOT NULL                COMMENT '门店ID',
  `star`           TINYINT        NOT NULL                 COMMENT '星级 1至5',
  `content`        VARCHAR(1000)  NOT NULL DEFAULT ''      COMMENT '评价正文，机审已完成，人工状态见status',
  `emotion_tag`    VARCHAR(20)    NOT NULL DEFAULT ''      COMMENT '心情标签，筛选维度',
  `like_count`     INT UNSIGNED   NOT NULL DEFAULT 0       COMMENT '点赞数，可由明细重建',
  `is_anonymous`   TINYINT        NOT NULL DEFAULT 1       COMMENT '1匿名 0公开',
  `merchant_reply` VARCHAR(500)   NOT NULL DEFAULT ''      COMMENT '商家回复',
  `reply_time`     DATETIME(3)    DEFAULT NULL             COMMENT '回复时间',
  `is_top`         TINYINT        NOT NULL DEFAULT 0       COMMENT '是否置顶',
  `status`         TINYINT        NOT NULL DEFAULT 0       COMMENT '0待审 1通过 2驳回 3隐藏',
  `version`        INT UNSIGNED   NOT NULL DEFAULT 0       COMMENT '乐观锁版本',
  `deleted`        BIGINT UNSIGNED NOT NULL DEFAULT 0      COMMENT '逻辑删除 0未删，已删时为本行id',
  `created_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_order_item_del` (`order_item_id`, `deleted`),
  KEY `idx_prod_status_emotion_id` (`product_id`, `status`, `deleted`, `emotion_tag`, `id`),
  KEY `idx_prod_status_top_id` (`product_id`, `status`, `deleted`, `is_top`, `id`),
  KEY `idx_shop_status_created` (`shop_id`, `status`, `deleted`, `created_time`),
  KEY `idx_user_created` (`user_id`, `deleted`, `created_time`),
  CONSTRAINT `ck_star_range` CHECK (`star` BETWEEN 1 AND 5),
  CONSTRAINT `ck_comment_emotion` CHECK (`emotion_tag` = '' OR `emotion_tag` IN ('low','tired','anxious','happy','lonely','daily'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '商品评价表';

CREATE TABLE `t_product_comment_like` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '点赞记录ID，雪花算法',
  `comment_id`     BIGINT UNSIGNED NOT NULL                COMMENT '评价ID',
  `user_id`        BIGINT UNSIGNED NOT NULL                COMMENT '用户ID',
  `created_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '点赞时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_comment_user` (`comment_id`, `user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '评价点赞表（物理删除）';

CREATE TABLE `t_product_comment_material` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '素材ID，雪花算法',
  `product_id`     BIGINT UNSIGNED NOT NULL                COMMENT '商品ID',
  `emotion_tag`    VARCHAR(20)    NOT NULL                 COMMENT '心情标签',
  `material_text`  VARCHAR(500)   NOT NULL                 COMMENT '由真实评价提炼的话术',
  `like_ref`       INT            NOT NULL DEFAULT 0       COMMENT '参考点赞数',
  `status`         TINYINT        NOT NULL DEFAULT 1       COMMENT '1启用 0禁用',
  `version`        INT UNSIGNED   NOT NULL DEFAULT 0       COMMENT '乐观锁版本',
  `deleted`        BIGINT UNSIGNED NOT NULL DEFAULT 0      COMMENT '逻辑删除 0未删，已删时为本行id',
  `created_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_product_emotion_del` (`product_id`, `emotion_tag`, `deleted`),
  CONSTRAINT `ck_material_emotion` CHECK (`emotion_tag` IN ('low','tired','anxious','happy','lonely','daily'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '推荐素材表';

CREATE TABLE `t_user_address` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '地址ID，雪花算法',
  `user_id`        BIGINT UNSIGNED NOT NULL                COMMENT '用户ID',
  `receiver_name`  VARCHAR(50)    NOT NULL                 COMMENT '收货人',
  `phone_cipher`   VARBINARY(256) NOT NULL                 COMMENT '收货电话密文',
  `phone_mask`     VARCHAR(20)    NOT NULL DEFAULT ''      COMMENT '脱敏电话',
  `region`         VARCHAR(100)   NOT NULL DEFAULT ''      COMMENT '省市区',
  `detail`         VARCHAR(255)   NOT NULL                 COMMENT '详细地址',
  `is_default`     TINYINT        NOT NULL DEFAULT 0       COMMENT '是否默认地址',
  `deleted`        BIGINT UNSIGNED NOT NULL DEFAULT 0      COMMENT '逻辑删除 0未删，已删时为本行id',
  `created_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_user_deleted` (`user_id`, `deleted`, `is_default`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '收货地址表';

CREATE TABLE `t_chat_session` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '会话ID，内嵌用户ID后四位作基因',
  `user_id`        BIGINT UNSIGNED NOT NULL                COMMENT '用户ID，预留分片键',
  `source`         VARCHAR(10)    NOT NULL DEFAULT 'app'   COMMENT '来源 app/pc',
  `title`          VARCHAR(100)   NOT NULL DEFAULT '新的对话' COMMENT '会话标题',
  `last_message`   VARCHAR(200)   NOT NULL DEFAULT ''      COMMENT '最后消息摘要，已脱敏',
  `last_message_time` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '最后消息时间，列表排序',
  `message_count`  INT UNSIGNED   NOT NULL DEFAULT 0       COMMENT '消息条数',
  `last_seq`       INT UNSIGNED   NOT NULL DEFAULT 0       COMMENT '已分配最大序号，与count解耦',
  `model_version`  VARCHAR(50)    NOT NULL DEFAULT ''      COMMENT '生成模型版本',
  `prompt_version` VARCHAR(20)    NOT NULL DEFAULT ''      COMMENT '提示词版本',
  `status`         TINYINT        NOT NULL DEFAULT 1       COMMENT '1进行中 2已归档',
  `version`        INT UNSIGNED   NOT NULL DEFAULT 0       COMMENT '乐观锁版本',
  `deleted`        BIGINT UNSIGNED NOT NULL DEFAULT 0      COMMENT '逻辑删除 0未删，已删时为本行id',
  `created_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_user_list` (`user_id`, `deleted`, `last_message_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '对话会话表';

CREATE TABLE `t_chat_message` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '消息ID，雪花算法',
  `session_id`     BIGINT UNSIGNED NOT NULL                COMMENT '会话ID，预留分片键',
  `user_id`        BIGINT UNSIGNED NOT NULL                COMMENT '用户ID，用于删除权路由',
  `seq`            INT UNSIGNED   NOT NULL                 COMMENT '会话内递增序号，由t_chat_session.last_seq分配',
  `role`           VARCHAR(10)    NOT NULL                 COMMENT 'user/assistant/system',
  `content_cipher` BLOB           NOT NULL                 COMMENT '对话原文密文，AES-GCM，留存6个月；删除会话时物理删除',
  `emotion_tag`    VARCHAR(20)    NOT NULL DEFAULT ''      COMMENT '情绪标签，仅用户消息',
  `token_count`    INT UNSIGNED   NOT NULL DEFAULT 0       COMMENT '模型token消耗量，用于成本核算',
  `has_recommend`  TINYINT        NOT NULL DEFAULT 0       COMMENT '是否含商品推荐',
  `finish_state`   TINYINT        NOT NULL DEFAULT 1       COMMENT '完成度 1完整 2部分生成 3降级兜底',
  `safety_flag`    TINYINT        NOT NULL DEFAULT 0       COMMENT '安全处置 0正常 1输入拦截 2输出拦截 3危机干预',
  `created_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '写入时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_session_seq` (`session_id`, `seq`),
  KEY `idx_user_created` (`user_id`, `created_time`),
  KEY `idx_created` (`created_time`),
  CONSTRAINT `ck_msg_emotion` CHECK (`emotion_tag` = '' OR `emotion_tag` IN ('low','tired','anxious','happy','lonely','daily'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '对话消息表（物理删除）';

CREATE TABLE `t_chat_recommend` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '推荐记录ID，雪花算法',
  `session_id`     BIGINT UNSIGNED NOT NULL                COMMENT '会话ID，与消息表同片',
  `message_id`     BIGINT UNSIGNED NOT NULL                COMMENT '来源消息ID',
  `user_id`        BIGINT UNSIGNED NOT NULL                COMMENT '用户ID',
  `product_id`     BIGINT UNSIGNED NOT NULL                COMMENT '被推荐商品ID',
  `emotion_tag`    VARCHAR(20)    NOT NULL DEFAULT ''      COMMENT '推荐时心情标签',
  `slot`           TINYINT        NOT NULL DEFAULT 1       COMMENT '本次推荐内序号',
  `clicked`        TINYINT        NOT NULL DEFAULT 0       COMMENT '是否点击',
  `ordered`        TINYINT        NOT NULL DEFAULT 0       COMMENT '是否成单',
  `order_id`       BIGINT UNSIGNED DEFAULT NULL            COMMENT '成单订单ID，归因回写依据',
  `clicked_time`   DATETIME(3)    DEFAULT NULL             COMMENT '点击时间',
  `ordered_time`   DATETIME(3)    DEFAULT NULL             COMMENT '成单时间',
  `created_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '推荐时间',
  `updated_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_msg_slot` (`message_id`, `slot`),
  UNIQUE KEY `uk_msg_product` (`message_id`, `product_id`),
  KEY `idx_session` (`session_id`, `id`),
  KEY `idx_prod_created` (`product_id`, `created_time`),
  KEY `idx_order` (`order_id`),
  CONSTRAINT `ck_rec_emotion` CHECK (`emotion_tag` = '' OR `emotion_tag` IN ('low','tired','anxious','happy','lonely','daily'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '对话推荐明细，支撑转化率统计与归因';

CREATE TABLE `t_order_info` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '订单ID，雪花算法',
  `order_no`       VARCHAR(32)    NOT NULL                 COMMENT '订单号，末四位内嵌用户ID后四位（基因法）',
  `user_id`        BIGINT UNSIGNED NOT NULL                COMMENT '用户ID，预留分片键',
  `shop_id`        BIGINT UNSIGNED NOT NULL                COMMENT '门店ID',
  `total_amount`   DECIMAL(10,2)  NOT NULL                 COMMENT '商品总额',
  `discount_amount` DECIMAL(10,2) NOT NULL DEFAULT 0.00    COMMENT '优惠金额，用券时为券面额，未用券为0',
  `user_coupon_id` BIGINT UNSIGNED DEFAULT NULL            COMMENT '使用的用户券ID，未用券为空',
  `delivery_fee`   DECIMAL(10,2)  NOT NULL DEFAULT 0.00    COMMENT '配送费',
  `pay_amount`     DECIMAL(10,2)  NOT NULL                 COMMENT '实付金额',
  `delivery_type`  TINYINT        NOT NULL                 COMMENT '1自取 2配送',
  `address_id`     BIGINT UNSIGNED DEFAULT NULL            COMMENT '收货地址ID，自取为空',
  `receiver_name`  VARCHAR(50)    NOT NULL DEFAULT ''      COMMENT '收货人快照',
  `receiver_phone_cipher` VARBINARY(256) DEFAULT NULL      COMMENT '收货电话密文快照',
  `receiver_phone_mask`  VARCHAR(20) NOT NULL DEFAULT ''   COMMENT '收货电话脱敏快照',
  `receiver_address` VARCHAR(255) NOT NULL DEFAULT ''      COMMENT '收货地址快照',
  `remark`         VARCHAR(200)   NOT NULL DEFAULT ''      COMMENT '订单备注',
  `idempotent_token` VARCHAR(64)  NOT NULL                 COMMENT '下单幂等令牌，接口必填，禁止空串',
  `status`         VARCHAR(20)    NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING/PAID/MAKING/DELIVERING/DONE/CANCELLED/REFUNDED；退款进度由金额字段表达',
  `expire_time`    DATETIME(3)    DEFAULT NULL             COMMENT '待支付超时时间，超时释放库存',
  `pay_time`       DATETIME(3)    DEFAULT NULL             COMMENT '支付完成时间',
  `cancel_time`    DATETIME(3)    DEFAULT NULL             COMMENT '取消时间',
  `cancel_reason`  VARCHAR(100)   NOT NULL DEFAULT ''      COMMENT '取消原因',
  `stock_released` TINYINT        NOT NULL DEFAULT 0       COMMENT '库存是否已回补 0否 1是，回补唯一凭据',
  `refunded_amount` DECIMAL(10,2) NOT NULL DEFAULT 0.00    COMMENT '已成功退款金额',
  `refunding_amount` DECIMAL(10,2) NOT NULL DEFAULT 0.00   COMMENT '在途退款金额（申请到成功之间），驳回或失败时释放',
  `sold_counted`   TINYINT        NOT NULL DEFAULT 0       COMMENT '销量是否已累计 0否 1是，累计唯一凭据',
  `version`        INT UNSIGNED   NOT NULL DEFAULT 0       COMMENT '乐观锁版本，状态流转校验',
  `deleted`        BIGINT UNSIGNED NOT NULL DEFAULT 0      COMMENT '逻辑删除 0未删，已删时为本行id',
  `created_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_order_no` (`order_no`),
  UNIQUE KEY `uk_user_idem` (`user_id`, `idempotent_token`),
  KEY `idx_user_status_created` (`user_id`, `deleted`, `status`, `created_time`),
  KEY `idx_shop_status_created` (`shop_id`, `status`, `deleted`, `created_time`),
  KEY `idx_status_expire` (`status`, `expire_time`),
  CONSTRAINT `ck_idem_not_blank` CHECK (`idempotent_token` <> ''),
  CONSTRAINT `ck_pay_amount_non_negative` CHECK (`pay_amount` >= 0),
  CONSTRAINT `ck_refund_not_exceed` CHECK (`refunded_amount` >= 0 AND `refunding_amount` >= 0
    AND `refunded_amount` + `refunding_amount` <= `pay_amount`),
  CONSTRAINT `ck_pending_has_expire` CHECK (`status` <> 'PENDING' OR `expire_time` IS NOT NULL)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '订单主表';

CREATE TABLE `t_order_item` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '明细ID，雪花算法',
  `order_id`       BIGINT UNSIGNED NOT NULL                COMMENT '订单ID',
  `order_no`       VARCHAR(32)    NOT NULL                 COMMENT '订单号，冗余便于排查',
  `user_id`        BIGINT UNSIGNED NOT NULL                COMMENT '用户ID，与主表同分片键',
  `shop_id`        BIGINT UNSIGNED NOT NULL                COMMENT '门店ID',
  `product_id`     BIGINT UNSIGNED NOT NULL                COMMENT '商品ID',
  `product_name`   VARCHAR(100)   NOT NULL                 COMMENT '商品名称快照',
  `product_image`  VARCHAR(255)   NOT NULL DEFAULT ''      COMMENT '主图快照',
  `spec_snapshot`  JSON           DEFAULT NULL             COMMENT '规格快照：甜度/冰度/加料',
  `unit_price`     DECIMAL(10,2)  NOT NULL                 COMMENT '成交单价快照',
  `quantity`       INT UNSIGNED   NOT NULL                 COMMENT '数量',
  `subtotal`       DECIMAL(10,2)  NOT NULL                 COMMENT '小计=单价*数量',
  `commented`      TINYINT        NOT NULL DEFAULT 0       COMMENT '是否已评价 0否 1是',
  `refund_status`  TINYINT        NOT NULL DEFAULT 0       COMMENT '0无 1已废弃(历史) 2部分退 3全退，由refunded_quantity派生；退款中看refunding_quantity>0',
  `refunded_quantity` INT UNSIGNED NOT NULL DEFAULT 0     COMMENT '已退数量',
  `refunding_quantity` INT UNSIGNED NOT NULL DEFAULT 0    COMMENT '在途退款数量，驳回或失败时释放',
  `created_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_order` (`order_id`),
  KEY `idx_user_product` (`user_id`, `product_id`, `created_time`),
  CONSTRAINT `ck_qty_positive` CHECK (`quantity` > 0),
  CONSTRAINT `ck_refund_qty` CHECK (`refunded_quantity` + `refunding_quantity` <= `quantity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '订单明细表（随订单归档，不设逻辑删除）';

CREATE TABLE `t_payment` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '支付流水ID，雪花算法',
  `pay_no`         VARCHAR(32)    NOT NULL                 COMMENT '商户支付单号',
  `order_id`       BIGINT UNSIGNED NOT NULL                COMMENT '订单ID',
  `order_no`       VARCHAR(32)    NOT NULL                 COMMENT '订单号',
  `user_id`        BIGINT UNSIGNED NOT NULL                COMMENT '用户ID',
  `channel`        VARCHAR(20)    NOT NULL                 COMMENT 'WECHAT/ALIPAY/BALANCE',
  `amount`         DECIMAL(10,2)  NOT NULL                 COMMENT '支付金额',
  `status`         VARCHAR(20)    NOT NULL DEFAULT 'INIT'  COMMENT 'INIT/PAYING/SUCCESS/FAILED/CLOSED',
  `trade_no`       VARCHAR(64)    DEFAULT NULL             COMMENT '第三方交易号',
  `callback_raw`   TEXT           DEFAULT NULL             COMMENT '回调原文，留证',
  `pay_time`       DATETIME(3)    DEFAULT NULL             COMMENT '支付成功时间',
  `expire_time`    DATETIME(3)    NOT NULL                 COMMENT '支付超时时间',
  `version`        INT UNSIGNED   NOT NULL DEFAULT 0       COMMENT '乐观锁版本',
  `active_flag`    TINYINT        GENERATED ALWAYS AS (IF(`status` IN ('INIT','PAYING'), 1, NULL)) STORED COMMENT '活跃支付单标记，终态为NULL，配合唯一键保证单订单仅一条活跃',
  `created_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_pay_no` (`pay_no`),
  UNIQUE KEY `uk_order_active` (`order_id`, `active_flag`),
  UNIQUE KEY `uk_channel_trade` (`channel`, `trade_no`),
  KEY `idx_order` (`order_id`),
  KEY `idx_status_expire` (`status`, `expire_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '支付流水表（回调幂等核心）';

CREATE TABLE `t_mq_outbox` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '主键，雪花算法',
  `msg_id`         VARCHAR(64)    NOT NULL                 COMMENT '消息唯一标识，同时作消费幂等键',
  `topic`          VARCHAR(64)    NOT NULL                 COMMENT '消息主题',
  `biz_key`        VARCHAR(64)    NOT NULL DEFAULT ''      COMMENT '业务键，如订单号',
  `payload`        TEXT           NOT NULL                 COMMENT '消息体，含schema版本',
  `status`         TINYINT        NOT NULL DEFAULT 0       COMMENT '0待发送 1已发送 2失败待重试 3死信',
  `retry_count`    INT            NOT NULL DEFAULT 0       COMMENT '已重试次数',
  `next_retry_at`  DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '下次重试时间',
  `error_msg`      VARCHAR(500)   NOT NULL DEFAULT ''      COMMENT '最后一次失败原因',
  `sent_time`      DATETIME(3)    DEFAULT NULL             COMMENT '发送成功时间',
  `created_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_msg_id` (`msg_id`),
  KEY `idx_status_retry` (`status`, `next_retry_at`),
  KEY `idx_biz_key` (`biz_key`),
  KEY `idx_created` (`created_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '本地消息表';

CREATE TABLE `t_mq_consume_log` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '主键，雪花算法',
  `msg_id`         VARCHAR(64)    NOT NULL                 COMMENT '消息唯一标识',
  `consumer_group` VARCHAR(64)    NOT NULL                 COMMENT '消费组',
  `status`         TINYINT        NOT NULL DEFAULT 0       COMMENT '0消费中 1成功 2失败',
  `created_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_msg_group` (`msg_id`, `consumer_group`),
  KEY `idx_created` (`created_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '消费幂等表（与业务同事务）';

CREATE TABLE `t_drainage_record` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '引流记录ID，雪花算法',
  `user_id`        BIGINT UNSIGNED NOT NULL                COMMENT '用户ID',
  `channel`        VARCHAR(20)    NOT NULL                 COMMENT '来源渠道 APP/PC/SHARE',
  `channel_code`   VARCHAR(64)    NOT NULL DEFAULT ''      COMMENT '渠道码或短链标识',
  `code_id`        BIGINT UNSIGNED DEFAULT NULL            COMMENT '引流码ID，指向t_drainage_code',
  `session_id`     BIGINT UNSIGNED DEFAULT NULL            COMMENT '来源会话，PC种草归因',
  `product_id`     BIGINT UNSIGNED DEFAULT NULL            COMMENT '引导目标商品',
  `action`         VARCHAR(20)    NOT NULL DEFAULT 'VIEW'  COMMENT 'VIEW/CLICK/ORDER',
  `redeem_flag`    TINYINT        GENERATED ALWAYS AS (IF(`action`='ORDER', 1, NULL)) STORED COMMENT '核销标记，仅ORDER为1，其余NULL，用于每码每用户仅核销一次',
  `created_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '发生时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_code_user_redeem` (`code_id`, `user_id`, `redeem_flag`),
  KEY `idx_user_created` (`user_id`, `created_time`),
  KEY `idx_channel_code` (`channel_code`, `created_time`),
  KEY `idx_product` (`product_id`, `created_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '跨端引流记录表';

CREATE TABLE `t_notify_log` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '通知记录ID，雪花算法',
  `user_id`        BIGINT UNSIGNED NOT NULL                COMMENT '接收用户ID',
  `biz_type`       VARCHAR(20)    NOT NULL                 COMMENT 'ORDER/REFUND/COMMENT/SYSTEM',
  `biz_id`         VARCHAR(64)    NOT NULL DEFAULT ''      COMMENT '业务标识',
  `channel`        VARCHAR(20)    NOT NULL                 COMMENT 'SMS/PUSH/INBOX',
  `title`          VARCHAR(100)   NOT NULL DEFAULT ''      COMMENT '标题',
  `content`        VARCHAR(500)   NOT NULL DEFAULT ''      COMMENT '内容，已脱敏',
  `status`         TINYINT        NOT NULL DEFAULT 0       COMMENT '0待发 1成功 2失败 3死信',
  `retry_count`    INT            NOT NULL DEFAULT 0       COMMENT '已重试次数',
  `next_retry_at`  DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '下次重试时间',
  `error_msg`      VARCHAR(200)   NOT NULL DEFAULT ''      COMMENT '失败原因',
  `sent_time`      DATETIME(3)    DEFAULT NULL             COMMENT '发送时间',
  `created_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `idx_user_created` (`user_id`, `created_time`),
  KEY `idx_status_retry` (`status`, `next_retry_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '通知发送记录表';

CREATE TABLE `t_product_emotion` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '主键，雪花算法',
  `product_id`     BIGINT UNSIGNED NOT NULL                COMMENT '商品ID',
  `shop_id`        BIGINT UNSIGNED NOT NULL                COMMENT '门店ID，推荐按门店过滤',
  `emotion_tag`    VARCHAR(20)    NOT NULL                 COMMENT '心情标签',
  `weight`         INT            NOT NULL DEFAULT 0       COMMENT '推荐权重，越大越靠前',
  `deleted`        BIGINT UNSIGNED NOT NULL DEFAULT 0      COMMENT '逻辑删除 0未删，已删时为本行id',
  `created_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_prod_emotion_del` (`product_id`, `emotion_tag`, `deleted`),
  KEY `idx_emotion_shop_del_weight` (`emotion_tag`, `shop_id`, `deleted`, `weight`),
  CONSTRAINT `ck_emotion_enum` CHECK (`emotion_tag` IN ('low','tired','anxious','happy','lonely','daily'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '商品心情标签关联表（推荐主路径）';

CREATE TABLE `t_refund` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '退款单ID，雪花算法',
  `refund_no`      VARCHAR(32)    NOT NULL                 COMMENT '商户退款单号',
  `dedupe_key`     VARCHAR(64)    DEFAULT NULL             COMMENT '业务防重键：latepay:{paymentId} 迟到支付、duppay:{paymentId} 重复收款；GOODS 为空',
  `order_id`       BIGINT UNSIGNED NOT NULL                COMMENT '订单ID',
  `order_no`       VARCHAR(32)    NOT NULL                 COMMENT '订单号',
  `payment_id`     BIGINT UNSIGNED NOT NULL                COMMENT '原支付流水ID',
  `user_id`        BIGINT UNSIGNED NOT NULL                COMMENT '用户ID，预留分片键',
  `shop_id`        BIGINT UNSIGNED NOT NULL                COMMENT '门店ID',
  `refund_amount`  DECIMAL(10,2)  NOT NULL                 COMMENT '退款金额，可小于实付，支持部分退',
  `refund_type`    VARCHAR(20)    NOT NULL DEFAULT 'GOODS' COMMENT 'GOODS商品退款(动额度与明细) / DUP_PAY重复收款退还 / LATE_PAY超时后到账退还(均不动额度)',
  `reason`         VARCHAR(200)   NOT NULL DEFAULT ''      COMMENT '退款原因',
  `status`         VARCHAR(20)    NOT NULL DEFAULT 'APPLYING' COMMENT 'APPLYING/APPROVED/REJECTED/REFUNDING/SUCCESS/FAILED',
  `audit_user_id`  BIGINT UNSIGNED DEFAULT NULL            COMMENT '商家审核人',
  `audit_time`     DATETIME(3)    DEFAULT NULL             COMMENT '审核时间',
  `reject_reason`  VARCHAR(200)   NOT NULL DEFAULT ''      COMMENT '驳回原因',
  `channel_refund_no` VARCHAR(64) DEFAULT NULL             COMMENT '第三方退款单号，回调幂等',
  `success_time`   DATETIME(3)    DEFAULT NULL             COMMENT '退款成功时间',
  `version`        INT UNSIGNED   NOT NULL DEFAULT 0       COMMENT '乐观锁版本',
  `created_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_refund_no` (`refund_no`),
  UNIQUE KEY `uk_channel_refund` (`channel_refund_no`),
  UNIQUE KEY `uk_dedupe` (`dedupe_key`),
  KEY `idx_order` (`order_id`),
  KEY `idx_shop_status_created` (`shop_id`, `status`, `created_time`),
  CONSTRAINT `ck_refund_amount` CHECK (`refund_amount` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '退款单表';

CREATE TABLE `t_refund_item` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '退款明细ID，雪花算法',
  `refund_id`      BIGINT UNSIGNED NOT NULL                COMMENT '退款单ID',
  `order_id`       BIGINT UNSIGNED NOT NULL                COMMENT '订单ID，冗余列，按订单聚合退款免JOIN',
  `order_item_id`  BIGINT UNSIGNED NOT NULL                COMMENT '订单明细ID，定位退哪一杯',
  `quantity`       INT UNSIGNED    NOT NULL                COMMENT '退款数量',
  `amount`         DECIMAL(10,2)   NOT NULL                COMMENT '明细分摊退款金额',
  `created_time`   DATETIME(3)     NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_time`   DATETIME(3)     NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_refund_item` (`refund_id`, `order_item_id`),
  KEY `idx_order_item` (`order_item_id`),
  KEY `idx_order` (`order_id`),
  CONSTRAINT `ck_ri_qty` CHECK (`quantity` > 0),
  CONSTRAINT `ck_ri_amount` CHECK (`amount` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '退款明细表';

CREATE TABLE `t_drainage_code` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '引流码ID，雪花算法',
  `code`           VARCHAR(32)    NOT NULL                 COMMENT '口令或短链码',
  `type`           VARCHAR(20)    NOT NULL                 COMMENT 'QRCODE/WORD',
  `user_id`        BIGINT UNSIGNED DEFAULT NULL            COMMENT '生成者',
  `session_id`     BIGINT UNSIGNED DEFAULT NULL            COMMENT '来源会话，PC种草归因',
  `product_id`     BIGINT UNSIGNED DEFAULT NULL            COMMENT '目标商品',
  `expire_time`    DATETIME(3)    NOT NULL                 COMMENT '过期时间',
  `max_use`        INT            NOT NULL DEFAULT 0       COMMENT '最大使用次数，0不限',
  `used_count`     INT            NOT NULL DEFAULT 0       COMMENT '已使用次数',
  `status`         TINYINT        NOT NULL DEFAULT 1       COMMENT '1有效 0停用',
  `created_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_code` (`code`),
  KEY `idx_expire` (`status`, `expire_time`),
  KEY `idx_session` (`session_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '引流码表';

CREATE TABLE `t_crisis_event` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '事件ID，雪花算法',
  `user_id`        BIGINT UNSIGNED NOT NULL                COMMENT '用户ID',
  `session_id`     BIGINT UNSIGNED NOT NULL                COMMENT '会话ID',
  `message_id`     BIGINT UNSIGNED NOT NULL                COMMENT '触发消息ID',
  `risk_level`     TINYINT        NOT NULL                 COMMENT '1低 2中 3高',
  `trigger_rule`   VARCHAR(100)   NOT NULL DEFAULT ''      COMMENT '命中规则或模型判定',
  `status`         TINYINT        NOT NULL DEFAULT 0       COMMENT '0待接 1处理中 2已闭环 3误报',
  `handler_id`     BIGINT UNSIGNED DEFAULT NULL            COMMENT '处置人',
  `handle_note`    VARCHAR(500)   NOT NULL DEFAULT ''      COMMENT '处置记录',
  `accepted_time`  DATETIME(3)    DEFAULT NULL             COMMENT '受理时间，SLA 5分钟',
  `closed_time`    DATETIME(3)    DEFAULT NULL             COMMENT '闭环时间，SLA 30分钟',
  `created_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_time`   DATETIME(3)    NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_status_created` (`status`, `created_time`),
  KEY `idx_user` (`user_id`, `created_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '心理危机干预事件表（合规留证，不清理）';

CREATE TABLE `t_comment_image` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '图片ID，雪花算法',
  `comment_id`     BIGINT UNSIGNED NOT NULL                COMMENT '评价ID',
  `image_url`      VARCHAR(255)    NOT NULL                COMMENT '图片地址，指向对象存储',
  `sort_no`        TINYINT         NOT NULL DEFAULT 1      COMMENT '展示顺序 1至6',
  `created_time`   DATETIME(3)     NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_time`   DATETIME(3)     NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_comment_sort` (`comment_id`, `sort_no`),
  CONSTRAINT `ck_ci_sort` CHECK (`sort_no` BETWEEN 1 AND 6)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '评价图片表（随评价归档，物理删除，最多6张）';

CREATE TABLE `t_coupon` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '券模板ID，雪花算法',
  `name`           VARCHAR(50)     NOT NULL                 COMMENT '券名称，如“满30减5”',
  `threshold_amount` DECIMAL(10,2) NOT NULL DEFAULT 0.00   COMMENT '使用门槛，0为无门槛',
  `reduce_amount`  DECIMAL(10,2)   NOT NULL                 COMMENT '减免金额',
  `total_stock`    INT             NOT NULL DEFAULT 0       COMMENT '发放总量，0为不限',
  `issued_count`   INT UNSIGNED    NOT NULL DEFAULT 0       COMMENT '已领取数量，条件更新即闸门',
  `per_user_limit` TINYINT         NOT NULL DEFAULT 1       COMMENT '每人限领张数，本期固定1，由uk_user_coupon兜底',
  `valid_from`     DATETIME(3)     NOT NULL                 COMMENT '生效时间',
  `valid_to`       DATETIME(3)     NOT NULL                 COMMENT '失效时间，领取时快照到用户券',
  `status`         TINYINT         NOT NULL DEFAULT 1       COMMENT '1上架 0下架',
  `version`        INT UNSIGNED    NOT NULL DEFAULT 0       COMMENT '乐观锁版本',
  `deleted`        BIGINT UNSIGNED NOT NULL DEFAULT 0       COMMENT '逻辑删除 0未删，已删时为本行id',
  `created_time`   DATETIME(3)     NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_time`   DATETIME(3)     NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_status_valid` (`status`, `valid_to`, `deleted`),
  CONSTRAINT `ck_coupon_reduce` CHECK (`reduce_amount` > 0 AND `threshold_amount` >= 0),
  CONSTRAINT `ck_coupon_stock` CHECK (`total_stock` = 0 OR `issued_count` <= `total_stock`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '优惠券模板表';

CREATE TABLE `t_user_coupon` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '用户券ID，雪花算法',
  `coupon_id`      BIGINT UNSIGNED NOT NULL                COMMENT '券模板ID',
  `user_id`        BIGINT UNSIGNED NOT NULL                COMMENT '持有用户，预留分片键',
  `status`         TINYINT         NOT NULL DEFAULT 0      COMMENT '0未使用 1已使用 2已过期 3已锁定，锁定即被订单占用',
  `order_id`       BIGINT UNSIGNED DEFAULT NULL            COMMENT '锁定或核销关联的订单ID',
  `received_time`  DATETIME(3)     NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '领取时间',
  `used_time`      DATETIME(3)     DEFAULT NULL             COMMENT '核销时间，支付成功时写入',
  `expire_time`    DATETIME(3)     NOT NULL                 COMMENT '失效时间，领取时从模板快照',
  `version`        INT UNSIGNED    NOT NULL DEFAULT 0       COMMENT '乐观锁版本',
  `created_time`   DATETIME(3)     NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_time`   DATETIME(3)     NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_coupon` (`user_id`, `coupon_id`),
  KEY `idx_user_status` (`user_id`, `status`, `expire_time`),
  KEY `idx_coupon` (`coupon_id`),
  KEY `idx_order` (`order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '用户优惠券表（券实例，不物理删除）';

CREATE TABLE `t_user_memory` (
  `id`             BIGINT UNSIGNED NOT NULL                COMMENT '记忆ID，雪花算法',
  `user_id`        BIGINT UNSIGNED NOT NULL                COMMENT '用户ID，跨会话记忆归属，预留分片键',
  `memory_key`     VARCHAR(64)     NOT NULL                 COMMENT '记忆键，同一用户内唯一，如 sweet_pref/favorite_product',
  `memory_value`   VARCHAR(500)    NOT NULL                 COMMENT '记忆值，自然语言事实，供总控模型注入提示词',
  `memory_type`    VARCHAR(20)     NOT NULL DEFAULT 'PREF'  COMMENT 'PREF偏好/FACT事实/EVENT事件',
  `confidence`     DECIMAL(3,2)    NOT NULL DEFAULT 0.80   COMMENT '置信度 0.00-1.00，低于阈值不注入',
  `source_session_id` BIGINT UNSIGNED DEFAULT NULL          COMMENT '产生该记忆的会话ID，NULL为系统写入',
  `hit_count`      INT UNSIGNED    NOT NULL DEFAULT 0       COMMENT '被注入次数，用于热度排序',
  `last_hit_time`  DATETIME(3)     DEFAULT NULL             COMMENT '最近一次注入时间',
  `status`         TINYINT         NOT NULL DEFAULT 1       COMMENT '1有效 0失效',
  `version`        INT UNSIGNED    NOT NULL DEFAULT 0       COMMENT '乐观锁版本',
  `deleted`        BIGINT UNSIGNED NOT NULL DEFAULT 0       COMMENT '逻辑删除 0未删，已删时为本行id',
  `created_time`   DATETIME(3)     NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  `updated_time`   DATETIME(3)     NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_key_del` (`user_id`, `memory_key`, `deleted`),
  KEY `idx_user_status_hit` (`user_id`, `status`, `deleted`, `hit_count`),
  CONSTRAINT `ck_memory_type` CHECK (`memory_type` IN ('PREF','FACT','EVENT')),
  CONSTRAINT `ck_memory_conf` CHECK (`confidence` >= 0.00 AND `confidence` <= 1.00)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT '用户长期记忆表（跨会话，供总控模型注入）';

-- <<< BASELINE END

-- ============================================================
-- 第2段  关键 DML（Mapper 与定时任务引用；:param 为 MyBatis 占位符）
-- 本段由应用执行，禁止直接 source 进 MySQL；MVP 无存量库，故不维护升级脚本
-- 规约1：计数增减先 CAS 抢凭据，凭据与数据同事务
-- 规约2：凡状态枚举必须有唯一写入方，分支穷尽，空格即缺陷
-- 规约3：唯一键/白名单/额度字段必须写明作用域与反例
-- 规约4：订单与支付同事务，一律先锁 t_order_info 再锁 t_payment
-- 规约5：生成列禁止参与 INSERT/UPDATE，实体须标 FieldStrategy.NEVER（同 @Version 禁令）
-- ============================================================
-- 2.1 库存扣减：条件更新即 CAS，affected=0 即库存不足；销量不在下单时增加
UPDATE `t_product`
   SET `stock` = `stock` - :qty,
       `updated_time` = CURRENT_TIMESTAMP(3)
 WHERE `id` = :productId AND `status` = 1 AND `deleted` = 0 AND `stock` >= :qty;

-- 2.2a-1 支付回调入口：先锁订单行（锁顺序第一）
SELECT `status`, `pay_amount`, `pay_time`, `refunded_amount`, `refunding_amount`
  FROM `t_order_info` WHERE `id` = :orderId FOR UPDATE;

-- 2.2a-2 支付单落账：真实收款必须留证，任何回调路径都先执行本句
UPDATE `t_payment`
   SET `status` = 'SUCCESS', `trade_no` = :tradeNo, `pay_time` = CURRENT_TIMESTAMP(3),
       `callback_raw` = :raw, `version` = `version` + 1
 WHERE `id` = :paymentId AND `status` IN ('INIT','PAYING');
-- affected=1 → 首次落账，继续 2.2a-3
-- affected=0 → 该支付单已终态：SUCCESS 为重复回调，幂等返回；CLOSED 转 2.7-1 分流；
--              FAILED 拒绝并告警（终态不可复活）
-- 撞 uk_channel_trade → 同一 trade_no 已落过账，幂等返回

-- 2.2a-3 订单状态判定与流转（金额先判，再按 7 态穷尽分支，无 default）
-- ① pay_amount <> :callbackAmount → 拒绝并告警、落审计；支付单已落账保留证据，订单零写操作
-- ② PENDING → 执行下方 CAS，随后同事务执行 2.2c
-- ③ CANCELLED → 走 2.2b 迟到支付自动退款（不改订单状态）
-- ④ PAID / MAKING / DELIVERING / DONE → 另一笔支付已完成，订单零写操作；
--    若本笔为新落账，插 t_refund(refund_type='DUP_PAY', dedupe_key='duppay:{paymentId}')
-- ⑤ REFUNDED → 幂等返回，由退款任务推进
UPDATE `t_order_info`
   SET `status` = 'PAID', `pay_time` = CURRENT_TIMESTAMP(3), `version` = `version` + 1
 WHERE `id` = :orderId AND `status` = 'PENDING';
-- affected=0 → 并发已被他处流转，按 2.2a-3 分支处理，禁止直接返回成功
-- 本句与 2.2c 必须同一本地事务；中途崩溃整体回滚，由第三方回调重试驱动

-- 2.2b 迟到支付：只退钱，不动订单额度、不动明细、不改订单状态（CANCELLED 是终态）
-- 金额上限对该笔支付单校验：refund_amount <= t_payment.amount
-- 防重粒度 = 一笔收款：dedupe_key='latepay:{paymentId}'，同一订单多笔迟到收款各自退
INSERT INTO `t_refund` (`id`,`refund_no`,`dedupe_key`,`order_id`,`order_no`,`payment_id`,
                        `user_id`,`shop_id`,`refund_amount`,`refund_type`,`reason`,`status`)
VALUES (:id,:refundNo,CONCAT('latepay:',:paymentId),:orderId,:orderNo,:paymentId,
        :userId,:shopId,:paidAmount,'LATE_PAY','支付超时后到账自动退款','APPROVED');
-- 撞 uk_dedupe → 同一笔收款已生成退款单，幂等返回
-- 之后：2.9c 置退款中 → 调第三方 → 2.9d 置成功。全程不碰 2.5a/b/d/e/f/g

-- 2.2c 销量累计：凭据 sold_counted 只可能 CAS 成功一次
-- 第一步：CAS 抢占累计权
UPDATE `t_order_info` SET `sold_counted` = 1
 WHERE `id` = :orderId AND `sold_counted` = 0 AND `status` IN ('PAID','MAKING','DELIVERING','DONE');
-- affected=0 → 已累计过，直接返回
-- 前提：上句 affected=1，才执行下一句
UPDATE `t_product` p
  JOIN `t_order_item` i ON i.`product_id` = p.`id`
   SET p.`sold_count` = p.`sold_count` + i.`quantity`
 WHERE i.`order_id` = :orderId AND p.`deleted` = 0;

-- 2.3 会话序号分配：UPDATE 与 SELECT 必须同事务同连接，事务只包这两条
UPDATE `t_chat_session`
   SET `last_seq` = `last_seq` + 1
 WHERE `id` = :sessionId AND `deleted` = 0;
SELECT `last_seq` FROM `t_chat_session` WHERE `id` = :sessionId;

-- 2.4 超时关单并回补库存：同一事务三步，CAS 成功是唯一凭据
-- 第一步：CAS 关单
UPDATE `t_order_info`
   SET `status` = 'CANCELLED', `cancel_time` = CURRENT_TIMESTAMP(3),
       `cancel_reason` = '支付超时', `version` = `version` + 1
 WHERE `id` = :orderId AND `status` = 'PENDING'
   AND `expire_time` < CURRENT_TIMESTAMP(3);
-- affected=0 → 已被支付或用户取消，直接返回，不做任何库存操作
-- 第二步：CAS 抢占回补权
UPDATE `t_order_info`
   SET `stock_released` = 1
 WHERE `id` = :orderId AND `status` = 'CANCELLED' AND `stock_released` = 0;
-- affected=0 → 已被他处回补，直接返回
-- 前提：上句 affected=1，才执行下一句
UPDATE `t_product` p
  JOIN `t_order_item` i ON i.`product_id` = p.`id`
   SET p.`stock` = p.`stock` + i.`quantity`
 WHERE i.`order_id` = :orderId AND p.`deleted` = 0;

-- 2.5a 商品退款申请（GOODS 专用；自动退款走 2.2b/2.7-1，不经过本段）
--      行锁 + 条件更新双保险；pay_time IS NOT NULL 保证“没收到钱不能退”
--      CANCELLED 不在此列：取消单必未收款，退款只存在自动退款一条路径
SELECT `pay_amount`, `refunded_amount`, `refunding_amount` FROM `t_order_info`
 WHERE `id` = :orderId
   AND `status` IN ('PAID','MAKING','DELIVERING','DONE')
   AND `pay_time` IS NOT NULL
   FOR UPDATE;
-- 无结果 → 拒绝，零写操作
UPDATE `t_order_info`
   SET `refunding_amount` = `refunding_amount` + :amount
 WHERE `id` = :orderId
   AND `pay_time` IS NOT NULL
   AND `refunded_amount` + `refunding_amount` + :amount <= `pay_amount`;
-- affected=0 即超额或未收款，抛业务异常回滚，t_refund 与 t_refund_item 不落库

-- 2.5b 商品退款成功：在途转已成功；唯一前置闸门是 2.9d affected=1，同事务
UPDATE `t_order_info`
   SET `refunding_amount` = `refunding_amount` - :amount,
       `refunded_amount`  = `refunded_amount`  + :amount
 WHERE `id` = :orderId AND `refunding_amount` >= :amount;
-- affected=0 → 额度不一致，回滚并告警（在途额度只能被消费一次）

-- 2.5c 驳回或失败：释放在途额度（漏掉这条，用户将永远无法二次退款）
UPDATE `t_order_info`
   SET `refunding_amount` = `refunding_amount` - :amount
 WHERE `id` = :orderId AND `refunding_amount` >= :amount;

-- 2.5d 明细在途转已退：必须在 2.9d 之后、同一事务内执行
--      本身是有界累加，不是幂等闸门，禁止单独抽出复用
UPDATE `t_order_item`
   SET `refunding_quantity` = `refunding_quantity` - :qty,
       `refunded_quantity`  = `refunded_quantity`  + :qty
 WHERE `id` = :itemId AND `refunding_quantity` >= :qty;
-- affected=0 → 在途数量不足，回滚

-- 2.5e 申请时占用明细在途数量（与 2.5a、2.9a 同事务）；占用与释放成对
UPDATE `t_order_item`
   SET `refunding_quantity` = `refunding_quantity` + :qty
 WHERE `id` = :itemId
   AND `refunded_quantity` + `refunding_quantity` + :qty <= `quantity`;
-- affected=0 → 超量，回滚

-- 2.5e-2 驳回或失败时释放明细在途数量（与 2.5c、2.9b/2.9e 同事务）
UPDATE `t_order_item`
   SET `refunding_quantity` = `refunding_quantity` - :qty
 WHERE `id` = :itemId AND `refunding_quantity` >= :qty;

-- 2.5f 退款成功后派生明细状态（紧跟 2.5d，同事务）
UPDATE `t_order_item`
   SET `refund_status` = CASE
         WHEN `refunded_quantity` = 0 THEN 0
         WHEN `refunded_quantity` < `quantity` THEN 2
         ELSE 3 END
 WHERE `id` = :itemId;

-- 2.5g 全额商品退款才改订单状态；部分退款保留履约态；免单（pay_amount=0）不参与
UPDATE `t_order_info`
   SET `status` = 'REFUNDED', `version` = `version` + 1
 WHERE `id` = :orderId AND `pay_amount` > 0
   AND `refunded_amount` >= `pay_amount`
   AND `status` NOT IN ('CANCELLED','REFUNDED');
-- 退款不退券：券在支付成功时已核销（2.10c），退款金额按实付计；运营补发走独立补券流程，不在退款链路内

-- 2.6 引流码核销：条件更新即闸门，affected=0 即失效、超限或过期
UPDATE `t_drainage_code`
   SET `used_count` = `used_count` + 1
 WHERE `id` = :codeId AND `status` = 1
   AND `expire_time` > CURRENT_TIMESTAMP(3)
   AND (`max_use` = 0 OR `used_count` < `max_use`);
-- affected=0 → 码不可用，拒绝核销，不写流水
-- 2.6-2 核销流水与上句同事务；uk_code_user_redeem 只约束 ORDER 行为每码每用户一次
INSERT INTO `t_drainage_record` (`id`,`user_id`,`channel`,`channel_code`,`code_id`,`session_id`,`product_id`,`action`)
VALUES (:id,:userId,:channel,:code,:codeId,:sessionId,:productId,'ORDER');
-- VIEW / CLICK 行为可多行，不受该唯一键限制

-- 2.7 发起支付：先锁订单并校验可支付（锁顺序第一），再关旧单、插新单
SELECT `status`, `expire_time` FROM `t_order_info`
 WHERE `id` = :orderId AND `status` = 'PENDING'
   AND `expire_time` > CURRENT_TIMESTAMP(3) FOR UPDATE;
-- 无结果 → 拒绝，提示订单状态不允许支付（防止已支付订单再次发起）
UPDATE `t_payment` SET `status` = 'CLOSED'
 WHERE `order_id` = :orderId AND `status` IN ('INIT','PAYING');
-- 正常路径不会产生第二条活跃单；uk_order_active 防的是实现漏掉上句这类代码缺陷

-- 2.7-1 已关闭支付单收到成功回调：落账已在 2.2a-2 完成，此处只按订单状态分流
-- ① 订单 PAID/MAKING/DELIVERING/DONE → 重复收款，插 t_refund(refund_type='DUP_PAY',
--    dedupe_key='duppay:{paymentId}')，金额 <= t_payment.amount；不碰订单额度与明细
-- ② 订单 PENDING → 本笔才是有效支付，执行 2.2a-3 与 2.2c
-- ③ 订单 CANCELLED → 按 2.2b 插 LATE_PAY 退款单，dedupe_key='latepay:{paymentId}'
-- ④ 订单 REFUNDED → 幂等返回，由退款任务推进

-- 2.8 履约流转（商家端 CAS，禁止跳跃；自取单不进 DELIVERING）
UPDATE `t_order_info`
   SET `status` = :toStatus, `version` = `version` + 1
 WHERE `id` = :orderId AND `shop_id` = :shopId AND `status` = :fromStatus;
-- affected=0 → 状态已变，拒绝并提示刷新
-- 合法边：PAID→MAKING；MAKING→DELIVERING（配送）/ DONE（自取）；DELIVERING→DONE

-- 2.8-1 用户主动取消：仅待支付可取消，随后同事务执行 2.4 第二、三步回补库存
UPDATE `t_order_info`
   SET `status` = 'CANCELLED', `cancel_time` = CURRENT_TIMESTAMP(3),
       `cancel_reason` = '用户取消', `version` = `version` + 1
 WHERE `id` = :orderId AND `user_id` = :userId AND `status` = 'PENDING';
-- affected=0 → 已支付或已取消，拒绝

-- 2.9a 商家审核通过：APPLYING → APPROVED（与 2.5a/2.5e 同事务）
UPDATE `t_refund` SET `status` = 'APPROVED', `audit_user_id` = :uid,
       `audit_time` = CURRENT_TIMESTAMP(3), `version` = `version` + 1
 WHERE `id` = :refundId AND `shop_id` = :shopId AND `status` = 'APPLYING';
-- affected=0 → 已被处理，拒绝

-- 2.9b 驳回：APPLYING → REJECTED（GOODS 须同事务执行 2.5c 与 2.5e-2 释放）
UPDATE `t_refund` SET `status` = 'REJECTED', `audit_user_id` = :uid,
       `audit_time` = CURRENT_TIMESTAMP(3), `reject_reason` = :reason, `version` = `version` + 1
 WHERE `id` = :refundId AND `shop_id` = :shopId AND `status` = 'APPLYING';

-- 2.9c 发起第三方退款：APPROVED → REFUNDING（写渠道退款单号）
UPDATE `t_refund` SET `status` = 'REFUNDING', `channel_refund_no` = :channelNo,
       `version` = `version` + 1
 WHERE `id` = :refundId AND `status` = 'APPROVED';
-- affected=0 → 已发起或已终态，禁止重复调第三方

-- 2.9d 退款成功：REFUNDING → SUCCESS，这是 2.5b/d/f/g 的唯一前置闸门
UPDATE `t_refund` SET `status` = 'SUCCESS', `success_time` = CURRENT_TIMESTAMP(3),
       `version` = `version` + 1
 WHERE `id` = :refundId AND `status` = 'REFUNDING';
-- affected=0 → 已处理过，直接返回，禁止执行 2.5b/d/f/g

-- 2.9e 退款失败：REFUNDING → FAILED（GOODS 须同事务 2.5c 与 2.5e-2 释放在途）
UPDATE `t_refund` SET `status` = 'FAILED', `version` = `version` + 1
 WHERE `id` = :refundId AND `status` = 'REFUNDING';

-- 2.9f 支付失败或过期关单：INIT/PAYING → FAILED/CLOSED（由支付查询任务或超时任务驱动）
UPDATE `t_payment` SET `status` = 'CLOSED', `version` = `version` + 1
 WHERE `id` = :paymentId AND `status` IN ('INIT','PAYING')
   AND `expire_time` < CURRENT_TIMESTAMP(3);
UPDATE `t_payment` SET `status` = 'FAILED', `version` = `version` + 1
 WHERE `id` = :paymentId AND `status` = 'PAYING' AND :channelFailed = 1;
-- CLOSED 释放 uk_order_active；用户可重新发起支付（2.7 会先锁订单校验）

-- 2.10a 领券：先 CAS 抢库存，再插用户券，两句同一事务
UPDATE `t_coupon`
   SET `issued_count` = `issued_count` + 1, `version` = `version` + 1
 WHERE `id` = :couponId AND `status` = 1 AND `deleted` = 0
   AND `valid_from` <= CURRENT_TIMESTAMP(3) AND `valid_to` > CURRENT_TIMESTAMP(3)
   AND (`total_stock` = 0 OR `issued_count` < `total_stock`);
-- affected=0 → 已领完、未开始、已过期或已下架，回滚并提示
INSERT INTO `t_user_coupon` (`id`,`coupon_id`,`user_id`,`status`,`received_time`,`expire_time`)
SELECT :id, `id`, :userId, 0, CURRENT_TIMESTAMP(3), `valid_to` FROM `t_coupon` WHERE `id` = :couponId;
-- 撞 uk_user_coupon → 该用户已领过，两句整体回滚（issued_count 一并回退），返回“重复领取”

-- 2.10b 下单锁券：与 2.1 扣库存、订单 INSERT 同一事务
UPDATE `t_user_coupon`
   SET `status` = 3, `order_id` = :orderId, `version` = `version` + 1
 WHERE `id` = :userCouponId AND `user_id` = :userId AND `status` = 0
   AND `expire_time` > CURRENT_TIMESTAMP(3);
-- affected=0 → 券已用、已过期或非本人，禁止下单
-- 门槛校验在应用层：订单商品总额 >= t_coupon.threshold_amount 才允许把券面额写入 discount_amount，
-- discount_amount 一旦落库即快照，券模板后续改价不影响历史订单

-- 2.10c 支付成功核销：紧跟 2.2a-3 置 PAID，同事务
UPDATE `t_user_coupon`
   SET `status` = 1, `used_time` = CURRENT_TIMESTAMP(3), `version` = `version` + 1
 WHERE `id` = :userCouponId AND `order_id` = :orderId AND `status` = 3;
-- affected=0 → 券状态异常，回滚并告警：不允许“钱已收、券仍锁定”

-- 2.10d 取消或超时释放：与 2.4 超时关单、2.8-1 用户取消同事务
UPDATE `t_user_coupon`
   SET `status` = 0, `order_id` = NULL, `version` = `version` + 1
 WHERE `order_id` = :orderId AND `status` = 3;
-- 已支付订单不走本句；退款不退券，见 2.5g 说明

-- 2.10e 过期扫描：只扫未使用态，锁定态先由 2.10d 释放再进入下一轮
UPDATE `t_user_coupon`
   SET `status` = 2, `version` = `version` + 1
 WHERE `status` = 0 AND `expire_time` < CURRENT_TIMESTAMP(3)
 LIMIT 500;

-- 退款不回补库存、不减销量：饮品已制作、物料已消耗。任何“对称回补”都是超卖。
-- （注：内容由AI生成）