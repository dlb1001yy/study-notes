-- ============================================================
-- AI 智能任务与交付物编排引擎 - MySQL DDL 脚本 V1.0
-- ============================================================

CREATE DATABASE IF NOT EXISTS engine DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE engine;

-- ------------------------------------------------------------
-- 任务表
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS t_task (
    task_id             VARCHAR(64)   NOT NULL COMMENT '任务 ID',
    tenant_id           VARCHAR(64)   NOT NULL COMMENT '租户 ID',
    creator_id          VARCHAR(64)   NOT NULL COMMENT '创建者 ID',
    task_type           VARCHAR(64)   NOT NULL COMMENT '任务类型',
    title               VARCHAR(256)           COMMENT '任务标题',
    description         TEXT                   COMMENT '任务描述',
    project_path        VARCHAR(1024)         COMMENT '项目根路径',
    tech_stack          VARCHAR(32)            COMMENT '技术栈',
    status              VARCHAR(32)   NOT NULL DEFAULT 'CREATED' COMMENT '任务状态',
    fingerprint         VARCHAR(128)           COMMENT '输入指纹',
    pattern_id          VARCHAR(64)            COMMENT '匹配的 Pattern ID',
    plan_id             VARCHAR(64)            COMMENT '关联的 Plan ID',
    dag_id              VARCHAR(64)            COMMENT '关联的 DAG ID',
    token_budget        BIGINT        NOT NULL DEFAULT 1000000 COMMENT 'Token 预算',
    token_used          BIGINT        NOT NULL DEFAULT 0 COMMENT '已用 Token',
    ai_call_count       INT           NOT NULL DEFAULT 0 COMMENT 'AI 调用次数',
    input_file_hashes   TEXT                   COMMENT '输入文件哈希列表（JSON）',
    artifact_ids        TEXT                   COMMENT '输出 Artifact ID 列表（JSON）',
    created_at          DATETIME(3)            COMMENT '创建时间',
    updated_at          DATETIME(3)            COMMENT '更新时间',
    started_at          DATETIME(3)            COMMENT '开始时间',
    finished_at         DATETIME(3)            COMMENT '完成时间',
    PRIMARY KEY (task_id),
    INDEX idx_tenant_status (tenant_id, status),
    INDEX idx_fingerprint (fingerprint),
    INDEX idx_creator (creator_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='任务表';

-- ------------------------------------------------------------
-- Plan 表
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS t_plan (
    plan_id                     VARCHAR(64)   NOT NULL COMMENT 'Plan ID',
    task_id                     VARCHAR(64)   NOT NULL COMMENT '任务 ID',
    tenant_id                   VARCHAR(64)   NOT NULL COMMENT '租户 ID',
    version                     INT           NOT NULL DEFAULT 1 COMMENT '版本号',
    title                       VARCHAR(256)           COMMENT 'Plan 标题',
    summary                     TEXT                   COMMENT 'Plan 摘要',
    steps_json                  LONGTEXT               COMMENT '步骤列表（JSON）',
    estimated_tokens            BIGINT        NOT NULL DEFAULT 0 COMMENT '预计 Token 消耗',
    estimated_duration_seconds  BIGINT        NOT NULL DEFAULT 0 COMMENT '预计执行时长（秒）',
    artifact_types              TEXT                   COMMENT '涉及的 Artifact 类型（JSON）',
    risk_assessment             TEXT                   COMMENT '风险评估',
    confirmed                   TINYINT(1)    NOT NULL DEFAULT 0 COMMENT '是否已确认',
    confirmed_by                VARCHAR(64)            COMMENT '确认人',
    confirmed_at                DATETIME(3)            COMMENT '确认时间',
    created_at                  DATETIME(3)            COMMENT '创建时间',
    updated_at                  DATETIME(3)            COMMENT '更新时间',
    PRIMARY KEY (plan_id),
    INDEX idx_task_id (task_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Plan 表';

-- ------------------------------------------------------------
-- Artifact 表（仅 ADOPTED 态写入数据库）
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS t_artifact (
    artifact_id         VARCHAR(64)   NOT NULL COMMENT 'Artifact ID',
    task_id             VARCHAR(64)   NOT NULL COMMENT '任务 ID',
    worker_id           VARCHAR(64)            COMMENT 'Worker ID',
    tenant_id           VARCHAR(64)   NOT NULL COMMENT '租户 ID',
    name                VARCHAR(256)           COMMENT 'Artifact 名称',
    type                VARCHAR(32)            COMMENT 'Artifact 类型',
    status              VARCHAR(32)   NOT NULL DEFAULT 'DRAFT' COMMENT 'Artifact 状态',
    file_path           VARCHAR(1024)          COMMENT '文件路径（ADOPTED 态）',
    content_hash        VARCHAR(128)           COMMENT '内容哈希（SHA-256）',
    mime_type           VARCHAR(128)           COMMENT 'MIME 类型',
    size                BIGINT        NOT NULL DEFAULT 0 COMMENT '文件大小（字节）',
    schema_valid        TINYINT(1)    NOT NULL DEFAULT 0 COMMENT 'Schema 校验结果',
    syntax_valid        TINYINT(1)    NOT NULL DEFAULT 0 COMMENT '语法校验结果',
    validation_error    TEXT                   COMMENT '校验错误信息',
    created_at          DATETIME(3)            COMMENT '创建时间',
    updated_at          DATETIME(3)            COMMENT '更新时间',
    adopted_at          DATETIME(3)            COMMENT '采纳时间',
    PRIMARY KEY (artifact_id),
    INDEX idx_task_id (task_id),
    INDEX idx_tenant_status (tenant_id, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Artifact 表';

-- ------------------------------------------------------------
-- Pattern 表
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS t_pattern (
    pattern_id              VARCHAR(64)   NOT NULL COMMENT 'Pattern ID',
    name                    VARCHAR(256)           COMMENT 'Pattern 名称',
    version                 VARCHAR(32)            COMMENT 'Pattern 版本',
    tech_stacks             TEXT                   COMMENT '适用技术栈（JSON）',
    task_types              TEXT                   COMMENT '适用任务类型（JSON）',
    match_rules_json        TEXT                   COMMENT '匹配规则（JSON）',
    filter_rules_json       TEXT                   COMMENT '过滤规则（JSON）',
    prompt_template_ids     TEXT                   COMMENT 'Prompt 模板 ID 列表（JSON）',
    schema_ids              TEXT                   COMMENT 'Schema ID 列表（JSON）',
    worker_config_json      TEXT                   COMMENT 'Worker 配置（JSON）',
    cache_policy_json       TEXT                   COMMENT '缓存策略（JSON）',
    token_budget            BIGINT        NOT NULL DEFAULT 0 COMMENT 'Token 预算',
    enabled                 TINYINT(1)    NOT NULL DEFAULT 1 COMMENT '是否启用',
    priority                INT           NOT NULL DEFAULT 5 COMMENT '优先级',
    created_at              DATETIME(3)            COMMENT '创建时间',
    updated_at              DATETIME(3)            COMMENT '更新时间',
    PRIMARY KEY (pattern_id),
    INDEX idx_enabled (enabled)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Pattern 表';

-- ------------------------------------------------------------
-- DAG 表
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS t_dag (
    dag_id          VARCHAR(64)   NOT NULL COMMENT 'DAG ID',
    task_id         VARCHAR(64)   NOT NULL COMMENT '任务 ID',
    plan_id         VARCHAR(64)            COMMENT 'Plan ID',
    tenant_id       VARCHAR(64)   NOT NULL COMMENT '租户 ID',
    nodes_json      LONGTEXT               COMMENT '节点列表（JSON）',
    edges_json      LONGTEXT               COMMENT '边列表（JSON）',
    status          VARCHAR(32)   NOT NULL DEFAULT 'PENDING' COMMENT 'DAG 状态',
    created_at      DATETIME(3)            COMMENT '创建时间',
    started_at      DATETIME(3)            COMMENT '开始时间',
    finished_at     DATETIME(3)            COMMENT '完成时间',
    PRIMARY KEY (dag_id),
    INDEX idx_task_id (task_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='DAG 表';

-- ------------------------------------------------------------
-- Worker 表
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS t_worker (
    worker_id       VARCHAR(64)   NOT NULL COMMENT 'Worker ID',
    dag_id          VARCHAR(64)   NOT NULL COMMENT 'DAG ID',
    node_id         VARCHAR(64)            COMMENT '节点 ID',
    task_id         VARCHAR(64)   NOT NULL COMMENT '任务 ID',
    tenant_id       VARCHAR(64)   NOT NULL COMMENT '租户 ID',
    worker_type     VARCHAR(64)            COMMENT 'Worker 类型',
    status          VARCHAR(32)   NOT NULL DEFAULT 'PENDING' COMMENT 'Worker 状态',
    context_ref     VARCHAR(128)           COMMENT 'Context 引用',
    artifact_id     VARCHAR(64)            COMMENT '输出 Artifact ID',
    requires_ai     TINYINT(1)    NOT NULL DEFAULT 0 COMMENT '是否需要 AI 调用',
    ai_call_count   INT           NOT NULL DEFAULT 0 COMMENT 'AI 调用次数',
    token_used      BIGINT        NOT NULL DEFAULT 0 COMMENT 'Token 消耗',
    started_at      DATETIME(3)            COMMENT '开始时间',
    finished_at     DATETIME(3)            COMMENT '完成时间',
    error_message   TEXT                   COMMENT '错误信息',
    retry_count     INT           NOT NULL DEFAULT 0 COMMENT '重试次数',
    max_retry       INT           NOT NULL DEFAULT 3 COMMENT '最大重试次数',
    PRIMARY KEY (worker_id),
    INDEX idx_dag_id (dag_id),
    INDEX idx_task_id (task_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Worker 表';

-- ------------------------------------------------------------
-- AI Provider 表
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS t_ai_provider (
    provider_id             VARCHAR(64)   NOT NULL COMMENT 'Provider ID',
    name                    VARCHAR(128)           COMMENT 'Provider 名称',
    type                    VARCHAR(32)            COMMENT 'Provider 类型',
    base_url                VARCHAR(512)           COMMENT 'API Base URL',
    api_key                 VARCHAR(512)           COMMENT 'API Key（加密存储）',
    default_model           VARCHAR(128)           COMMENT '默认模型',
    supported_models        TEXT                   COMMENT '支持的模型列表（JSON）',
    qps_limit               INT           NOT NULL DEFAULT 10 COMMENT 'QPS 限制',
    concurrency_limit       INT           NOT NULL DEFAULT 5 COMMENT '并发数限制',
    enabled                 TINYINT(1)    NOT NULL DEFAULT 1 COMMENT '是否启用',
    created_at              DATETIME(3)            COMMENT '创建时间',
    updated_at              DATETIME(3)            COMMENT '更新时间',
    PRIMARY KEY (provider_id),
    INDEX idx_enabled (enabled)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI Provider 表';

-- ------------------------------------------------------------
-- AI 调用记录表
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS t_ai_call_record (
    record_id              VARCHAR(64)   NOT NULL COMMENT '记录 ID',
    tenant_id              VARCHAR(64)   NOT NULL COMMENT '租户 ID',
    user_id                VARCHAR(64)            COMMENT '用户 ID',
    task_id                VARCHAR(64)            COMMENT '任务 ID',
    worker_id              VARCHAR(64)            COMMENT 'Worker ID',
    provider_id            VARCHAR(64)            COMMENT 'Provider ID',
    model                  VARCHAR(128)           COMMENT '模型名称',
    prompt_template_id     VARCHAR(64)            COMMENT 'Prompt 模板 ID',
    prompt_version         VARCHAR(32)            COMMENT 'Prompt 版本',
    input_tokens           INT           NOT NULL DEFAULT 0 COMMENT '输入 Token 数',
    output_tokens          INT           NOT NULL DEFAULT 0 COMMENT '输出 Token 数',
    total_tokens           INT           NOT NULL DEFAULT 0 COMMENT '总 Token 数',
    duration_ms            BIGINT        NOT NULL DEFAULT 0 COMMENT '调用耗时（毫秒）',
    status                 VARCHAR(32)            COMMENT '调用状态',
    error_message          TEXT                   COMMENT '错误信息',
    cache_hit              TINYINT(1)    NOT NULL DEFAULT 0 COMMENT '是否命中缓存',
    called_at              DATETIME(3)            COMMENT '调用时间',
    PRIMARY KEY (record_id),
    INDEX idx_tenant_called (tenant_id, called_at),
    INDEX idx_task_id (task_id),
    INDEX idx_worker_id (worker_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI 调用记录表';
