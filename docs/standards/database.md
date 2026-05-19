# 数据库规范

## 适用范围

本规范适用于 BoostClaw 项目中所有数据存储相关的设计与实现，包括：
- 本地数据库（SQLite / LevelDB）
- 远程数据库（MySQL / PostgreSQL）
- 向量数据库（用于 Agent 检索）
- 缓存系统（Redis）

---

## 数据分类

### 1. 用户配置数据
**特点：** 写入少、读取频繁、需要持久化  
**存储：** 本地 SQLite + 云端同步  
**示例：**
- 用户偏好设置
- API 密钥（加密存储）
- 审批阈值配置

### 2. 营销业务数据
**特点：** 读写频繁、有时效性  
**存储：** 远程数据库 + 本地缓存  
**示例：**
- 活动记录
- 受众包
- 线索数据
- 投放记录

### 3. Agent 上下文数据
**特点：** 临时性、量大、可丢弃  
**存储：** 内存 + 本地文件系统  
**示例：**
- 对话历史
- 任务执行日志
- 中间结果

### 4. 分析报表数据
**特点：** 只读、聚合查询、历史追溯  
**存储：** 远程数据库（分区表）  
**示例：**
- 消耗统计
- 转化数据
- ROI 报表

---

## 表设计规范

### 命名约定

```sql
-- 表名：复数、小写、下划线分隔
CREATE TABLE marketing_campaigns (...);
CREATE TABLE audience_segments (...);
CREATE TABLE lead_records (...);

-- 字段名：小写、下划线分隔
CREATE TABLE users (
    id          BIGINT PRIMARY KEY,
    created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 索引名：idx_表名_字段名
CREATE INDEX idx_campaigns_status ON marketing_campaigns(status);

-- 唯一索引：uq_表名_字段名
CREATE UNIQUE INDEX uq_users_email ON users(email);
```

### 必填字段

所有业务表必须包含：
```sql
id              BIGINT PRIMARY KEY AUTO_INCREMENT,
created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
updated_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
created_by      VARCHAR(64) NOT NULL,  -- 创建人 ID
tenant_id       VARCHAR(64) NOT NULL   -- 租户 ID（多租户隔离）
```

### 软删除

敏感业务数据必须使用软删除：
```sql
is_deleted      TINYINT(1) NOT NULL DEFAULT 0,
deleted_at      TIMESTAMP NULL,
deleted_by      VARCHAR(64) NULL
```

---

## 索引规范

### 必须创建索引的场景

| 场景 | 说明 |
|------|------|
| 主键/外键 | 强制 |
| WHERE 条件字段 | 查询频率 > 10 次/天 |
| ORDER BY 字段 | 排序查询 |
| JOIN 字段 | 关联查询 |
| 唯一约束字段 | 强制 |

### 索引设计原则

1. **最左前缀原则**：复合索引注意字段顺序
   ```sql
   -- 好的设计
   CREATE INDEX idx_campaigns_tenant_status ON marketing_campaigns(tenant_id, status);
   -- 查询：WHERE tenant_id = ? AND status = ?

   -- 无效查询（跳过最左前缀）
   SELECT * FROM marketing_campaigns WHERE status = 'active';
   ```

2. **覆盖索引**：查询字段都在索引中
   ```sql
   -- 覆盖索引查询
   CREATE INDEX idx_status_budget ON marketing_campaigns(status, budget);
   SELECT status, budget FROM marketing_campaigns WHERE status = 'active';
   ```

3. **避免过度索引**：单表索引不超过 5 个

### 禁止的索引设计

```sql
-- 禁止：在低基数字段上创建单列索引
CREATE INDEX idx_gender ON users(gender);  -- 只有 2 个值

-- 禁止：对长文本创建完整索引
CREATE INDEX idx_description ON campaigns(description);  -- TEXT 字段

-- 应该使用全文索引或前缀索引
CREATE INDEX idx_description_prefix ON campaigns(description(100));
```

---

## SQL 编写规范

### 禁止的操作

```sql
-- 禁止：无 WHERE 条件的全表更新
UPDATE marketing_campaigns SET status = 'paused';  -- ❌

-- 必须：带租户 ID 和条件
UPDATE marketing_campaigns
SET status = 'paused'
WHERE tenant_id = ? AND status = 'active';  -- ✓

-- 禁止：无 WHERE 条件的全表删除
DELETE FROM lead_records;  -- ❌

-- 必须：带条件且软删除
UPDATE lead_records
SET is_deleted = 1, deleted_at = NOW()
WHERE tenant_id = ? AND created_at < DATE_SUB(NOW(), INTERVAL 90 DAY);  -- ✓
```

### 分页查询

```sql
-- 禁止：深度分页
SELECT * FROM marketing_campaigns LIMIT 100000, 20;  -- ❌ 慢

-- 推荐：游标分页（基于 ID）
SELECT * FROM marketing_campaigns
WHERE tenant_id = ? AND id > ?
ORDER BY id
LIMIT 20;  -- ✓

-- 或：基于时间游标
SELECT * FROM marketing_campaigns
WHERE tenant_id = ? AND created_at > ?
ORDER BY created_at DESC
LIMIT 20;  -- ✓
```

### N+1 查询问题

```typescript
// ❌ 坏代码：N+1 查询
const campaigns = await db.query('SELECT * FROM marketing_campaigns WHERE tenant_id = ?', [tenantId]);
for (const campaign of campaigns) {
  const stats = await db.query('SELECT * FROM campaign_stats WHERE campaign_id = ?', [campaign.id]);
  campaign.stats = stats;
}

// ✓ 好代码：批量查询
const campaigns = await db.query('SELECT * FROM marketing_campaigns WHERE tenant_id = ?', [tenantId]);
const campaignIds = campaigns.map(c => c.id);
const stats = await db.query(
  'SELECT * FROM campaign_stats WHERE campaign_id IN (?)',
  [campaignIds]
);
// 在内存中组装
```

---

## 事务规范

### 必须使用事务的场景

| 场景 | 说明 |
|------|------|
| 多表写入 | 必须 |
| 跨服务调用 | 必须 |
| 资金相关操作 | 必须 |
| 状态机变更 | 必须 |

### 事务模板

```typescript
async function createCampaign(data: CreateCampaignDTO) {
  const queryClient = await db.createQueryClient();

  await queryClient.transaction(async (trx) => {
    // 1. 创建活动
    const campaignId = await trx.query(
      'INSERT INTO marketing_campaigns (...) VALUES (...)',
      [/* values */]
    );

    // 2. 创建受众包
    await trx.query(
      'INSERT INTO audience_segments (campaign_id, ...) VALUES (?, ...)',
      [campaignId, /* values */]
    );

    // 3. 记录操作日志
    await trx.query(
      'INSERT INTO operation_logs (...) VALUES (...)',
      [/* values */]
    );

    return campaignId;
  });
}
```

### 事务超时

- 默认事务超时：**30 秒**
- 长事务需单独审批：**> 60 秒**

---

## 数据脱敏规范

### 敏感数据分级

| 级别 | 数据类型 | 存储方式 |
|------|----------|----------|
| L1 - 极高 | API 密钥、密码 | 加密存储 (AES-256) |
| L2 - 高 | 手机号、身份证 | 脱敏存储 |
| L3 - 中 | 邮箱、地址 | 明文存储，访问控制 |
| L4 - 低 | 公开信息 | 明文存储 |

### 脱敏函数

```typescript
// 手机号：13812345678 → 138****5678
function maskPhone(phone: string): string {
  return phone.replace(/(\d{3})\d{4}(\d{4})/, '$1****$2');
}

// 身份证：330101199001011234 → 330101********1234
function maskIDCard(id: string): string {
  return id.replace(/(\d{6})\d{8}(\d{4})/, '$1********$2');
}

// 邮箱：test@example.com → t**t@example.com
function maskEmail(email: string): string {
  const [username, domain] = email.split('@');
  return `${username[0]}****${username[username.length - 1]}@${domain}`;
}
```

---

## 向量数据库规范

### 使用场景

- Agent 对话历史检索
- 营销文案相似度匹配
- 受众包语义搜索

### Schema 设计

```sql
-- 使用 pgvector 扩展
CREATE EXTENSION vector;

CREATE TABLE agent_memories (
    id        UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id VARCHAR(64) NOT NULL,
    content   TEXT NOT NULL,
    embedding vector(1536),  -- OpenAI embedding 维度
    metadata  JSONB NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 索引：IVFFlat 或 HNSW
CREATE INDEX idx_memories_embedding ON agent_memories
USING ivfflat (embedding vector_cosine_ops) WITH (lists = 100);
```

### 检索查询

```sql
-- 相似度搜索（余弦相似度）
SELECT content, metadata,
       1 - (embedding <=> $1::vector) AS similarity
FROM agent_memories
WHERE tenant_id = $2
ORDER BY embedding <=> $1::vector
LIMIT 10;
```

---

## 数据备份与恢复

### 备份策略

| 数据类型 | 频率 | 保留期 |
|----------|------|--------|
| 用户配置 | 实时同步 | 永久 |
| 业务数据 | 每日全量 + 每小时增量 | 90 天 |
| 日志数据 | 每周全量 | 30 天 |

### 恢复测试

- 每季度执行一次恢复演练
- 验证 RTO（恢复时间目标）< 4 小时
- 验证 RPO（恢复点目标）< 1 小时

---

## 性能优化

### 查询优化检查清单

- [ ] EXPLAIN 分析执行计划
- [ ] 检查是否走索引
- [ ] 检查是否有 filesort
- [ ] 检查是否有 temporary 表
- [ ] 检查扫描行数 vs 返回行数

### 慢查询阈值

| 操作 | 警告 | 严重 |
|------|------|------|
| 简单查询 | > 100ms | > 500ms |
| 复杂聚合 | > 500ms | > 2000ms |
| 批量写入 | > 1000ms | > 5000ms |

---

## 相关文档

- [架构总览](../architecture/index.md)
- [测试规范](testing.md)
- [隐性业务约定](../architecture/implicit-contracts.md)
