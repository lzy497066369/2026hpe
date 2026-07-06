# HPE 六一活动 H5 API 接口文档

版本：v0.1  
日期：2026-06-12  
接口前缀：`/api/v1`  
后端基线：`PHP + Laravel + MySQL + Redis + OSS/MinIO + Laravel Sanctum`  
参考来源：`doc/AI-开发执行手册.md`、`doc/开发需求-0609-v2.docx`、`frontend/src/services/modules/*`、`backend/routes/api.php`

## 1. 通用约定

### 1.1 请求约定

- 请求体默认使用 `application/json`。
- 登录后接口通过 `Authorization: Bearer <token>` 传递访问凭证。
- 所有时间字段使用 ISO 8601 字符串，例如 `2026-07-09T12:00:00+08:00`。
- 前后端接口字段统一使用前端当前类型中的驼峰命名，例如 `employeeNo`、`auditStatus`、`voteCount`。
- 数据库存储可使用下划线命名，但 `Resource` 输出必须转换成接口字段名。

### 1.2 统一成功返回

```json
{
  "code": 0,
  "message": "ok",
  "data": {},
  "request_id": "uuid"
}
```

### 1.3 统一分页返回

```json
{
  "code": 0,
  "message": "ok",
  "data": {
    "items": [],
    "pagination": {
      "page": 1,
      "pageSize": 10,
      "total": 100,
      "hasMore": true
    }
  },
  "request_id": "uuid"
}
```

### 1.4 统一错误返回

```json
{
  "code": 400100,
  "message": "作品状态不允许编辑",
  "data": null,
  "request_id": "uuid"
}
```

### 1.5 建议错误码范围

| 范围 | 模块 | 示例 |
| --- | --- | --- |
| `400000-400099` | 通用参数/鉴权 | 参数校验失败、未登录、无权限 |
| `400100-400199` | 登录与用户 | 员工不存在、邮箱不匹配、昵称不合法 |
| `400200-400299` | 报名资料 | 审核中不可修改、材料文件无效 |
| `400300-400399` | 作品 | 活动已结束、作品状态不可编辑、文件类型不支持 |
| `400400-400499` | 投票 | 今日票数不足、单作品票数超限、不能给自己投票 |
| `400500-400599` | 抽奖/领奖 | 未到开放时间、无抽奖资格、抽奖次数不足、领奖信息不可修改 |
| `400600-400699` | 上传 | 上传凭证过期、文件未完成、文件用途不匹配 |

## 2. 枚举定义

### 2.1 报名审核状态 `RegistrationAuditStatus`

| 值 | 说明 |
| --- | --- |
| `draft` | 草稿/未提交 |
| `submitted` | 已提交 |
| `under_review` | 审核中 |
| `approved` | 审核通过 |
| `rejected` | 审核拒绝 |

### 2.2 作品类型 `WorkType`

| 值 | 说明 |
| --- | --- |
| `traditional` | 传统创作 |
| `ai` | AI 创作 |

### 2.3 作品分组 `WorkGroup`

| 值 | 说明 |
| --- | --- |
| `children` | 儿童组 |
| `employee` | 员工组 |

### 2.4 作品审核状态 `WorkAuditStatus`

| 值 | 说明 |
| --- | --- |
| `draft` | 草稿 |
| `submitted` | 已提交 |
| `under_review` | 审核中 |
| `approved` | 审核通过 |
| `rejected` | 审核拒绝 |
| `published` | 已发布 |

### 2.5 作品发布状态 `WorkPublishStatus`

| 值 | 说明 |
| --- | --- |
| `hidden` | 不展示 |
| `published` | 前台展示 |

### 2.6 抽奖结果状态 `LotteryResultStatus`

| 值 | 说明 |
| --- | --- |
| `pending` | 待开奖/待确认 |
| `won` | 中奖 |
| `lost` | 未中奖 |

### 2.7 领奖方式 `PrizeClaimType`

| 值 | 说明 |
| --- | --- |
| `shipping` | 邮寄 |
| `pickup` | 现场/代领 |

### 2.8 上传用途 `UploadUsageType`

| 值 | 说明 |
| --- | --- |
| `registration_material` | 报名审核材料 |
| `work_cover` | 作品封面 |
| `work_content` | 作品内容文件 |

## 3. 数据结构

### 3.1 `AuthUser`

```json
{
  "id": "user-1",
  "name": "张三",
  "phone": "13800000000",
  "employeeNo": "E0001",
  "avatar": "https://example.com/avatar.png"
}
```

字段说明：

| 字段 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `id` | string | 是 | 用户 ID |
| `name` | string | 是 | 姓名 |
| `phone` | string | 否 | 电话 |
| `employeeNo` | string | 否 | 员工号 |
| `avatar` | string | 否 | 头像 URL |

### 3.2 `RegistrationProfile`

```json
{
  "id": "registration-1",
  "userId": "user-1",
  "employeeNo": "E0001",
  "name": "张三",
  "department": "市场部",
  "contact": "13800000000",
  "materialFileId": "file-1",
  "auditStatus": "under_review",
  "auditRemark": "",
  "submittedAt": "2026-06-12T10:00:00+08:00",
  "reviewedAt": null
}
```

### 3.3 `WorkItem`

```json
{
  "id": "work-1",
  "type": "traditional",
  "group": "employee",
  "title": "我的作品",
  "description": "作品说明",
  "employeeNo": "E0001",
  "coverUrl": "https://example.com/cover.jpg",
  "contentUrl": "https://example.com/work.mp4",
  "contentFileId": "file-2",
  "toolName": "",
  "promptText": "",
  "auditStatus": "published",
  "publishStatus": "published",
  "voteCount": 12
}
```

### 3.4 `VoteResult`

```json
{
  "workId": "work-1",
  "voteCount": 13,
  "remainingVotes": 4
}
```

### 3.5 `LotteryQualification`

```json
{
  "qualified": true,
  "chanceCount": 1,
  "usedCount": 0,
  "reason": ""
}
```

### 3.6 `LotteryRecord`

```json
{
  "id": "record-1",
  "resultStatus": "won",
  "prize": {
    "id": "prize-1",
    "name": "手有余香奖",
    "level": "vote_lucky",
    "imageUrl": "https://example.com/prize.png"
  },
  "drawnAt": "2026-07-09T10:00:00+08:00"
}
```

### 3.7 `PrizeClaimFormData`

```json
{
  "claimType": "shipping",
  "receiverName": "张三",
  "receiverPhone": "13800000000",
  "receiverAddress": "上海市",
  "pickupName": "",
  "pickupPhone": "",
  "pickupEmployeeNo": "",
  "pickupRemark": ""
}
```

### 3.8 `UploadedFileRecord`

```json
{
  "id": "file-1",
  "name": "work.mp4",
  "url": "https://example.com/work.mp4",
  "mimeType": "video/mp4",
  "size": 1024000,
  "usageType": "work_content",
  "isCommitted": false
}
```

### 3.9 `ProfileSummary`

```json
{
  "userId": "user-1",
  "name": "张三",
  "phone": "13800000000",
  "address": "上海市",
  "registrationStatus": "approved",
  "workCount": 2,
  "prizeCount": 1
}
```

## 4. 当前 H5 联调接口

本节接口与当前前端 `frontend/src/services/modules/*` 以及后端 `backend/routes/api.php` 对齐，应优先实现并保持字段稳定。

### 4.1 登录

接口：`POST /api/v1/auth/login`  
鉴权：否  
说明：根据员工号和邮箱校验员工基础信息表。测试阶段可允许白名单测试账号，正式上线前必须移除。

请求：

```json
{
  "employeeNo": "E0001",
  "email": "user@example.com"
}
```

响应 `data`：

```json
{
  "token": "access-token",
  "user": {
    "id": "user-1",
    "name": "张三",
    "phone": "13800000000",
    "employeeNo": "E0001",
    "avatar": ""
  }
}
```

业务规则：

- 必须校验员工号和邮箱同时匹配员工基础信息表。
- 昵称如在登录或资料维护中提交，必须限制特殊符号和敏感词。
- 登录成功后返回 Sanctum token。

常见错误：

| code | message |
| --- | --- |
| `400101` | 员工不存在 |
| `400102` | 员工号与邮箱不匹配 |
| `400103` | 测试账号不可用于正式环境 |

### 4.2 获取报名资料

接口：`GET /api/v1/registration/profile`  
鉴权：是  
说明：获取当前用户报名资料与审核状态。

响应 `data`：`RegistrationProfile`

业务规则：

- 没有提交过资料时可返回 `auditStatus: "draft"` 的默认结构。
- 前端只能展示状态，审核结果以后端为准。

### 4.3 提交报名资料

接口：`POST /api/v1/registration/submit`  
鉴权：是  
说明：提交多作品资格审核材料。

请求：

```json
{
  "employeeNo": "E0001",
  "name": "张三",
  "department": "市场部",
  "contact": "13800000000",
  "materialFileId": "file-1"
}
```

响应 `data`：`RegistrationProfile`

业务规则：

- 只有 `draft`、`rejected` 状态允许重新提交。
- `under_review` 状态不允许重复提交。
- `materialFileId` 必须属于当前用户，且 `usageType` 必须是 `registration_material`。
- 上传完成不等于报名提交成功，必须以后端业务提交结果为准。

常见错误：

| code | message |
| --- | --- |
| `400201` | 当前审核状态不允许提交 |
| `400202` | 材料文件不存在或不属于当前用户 |
| `400203` | 材料文件用途不正确 |

### 4.4 获取作品列表

接口：`GET /api/v1/works`  
鉴权：否  
说明：才艺大赛作品列表，支持筛选、搜索、排序和分页。

查询参数：

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `page` | number | 否 | 页码，默认 `1` |
| `pageSize` | number | 否 | 每页数量，默认 `10` |
| `group` | string | 否 | `children`、`employee` |
| `type` | string | 否 | `traditional`、`ai` |
| `keyword` | string | 否 | 作品 ID 序号，支持 `2`、`002`、`#002` |
| `sort` | string | 否 | 默认 `vote_desc`，按票数倒序 |

响应 `data`：

当前前端暂按数组消费：

```json
[
  {
    "id": "work-1",
    "type": "traditional",
    "group": "employee",
    "title": "我的作品",
    "description": "作品说明",
    "employeeNo": "E0001",
    "coverUrl": "https://example.com/cover.jpg",
    "contentUrl": "https://example.com/work.mp4",
    "contentFileId": "file-2",
    "toolName": "",
    "promptText": "",
    "auditStatus": "published",
    "publishStatus": "published",
    "voteCount": 12
  }
]
```

后续如改为分页结构，需要同步调整前端类型。

业务规则：

- 默认只返回 `publishStatus = published` 的作品。
- 排序默认按票数倒序。
- 搜索应支持作品标题、员工号、昵称。

### 4.5 获取作品详情

接口：`GET /api/v1/works/{workId}`  
鉴权：否  
说明：获取作品详情。

路径参数：

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `workId` | string | 是 | 作品 ID |

响应 `data`：`WorkItem`

业务规则：

- 未发布作品只有作者本人或后台管理员可查看。
- 前台公开访问时应隐藏不该展示的审核备注等后台字段。

### 4.6 投票

接口：`POST /api/v1/votes`  
鉴权：是  
说明：给作品投 1 票。

请求：

```json
{
  "workId": "work-1"
}
```

响应 `data`：

```json
{
  "workId": "work-1",
  "voteCount": 13,
  "remainingVotes": 4
}
```

业务规则：

- 每人每天获得 `5` 票。
- 当天用不完的票数可以累计，累计上限如需限制由后端配置。
- 每人每天最多给同一作品投 `3` 票。
- 不能给自己的作品投票。
- 只能给已发布作品投票。
- 需求 v2 已取消投票前确认弹窗，前端投票成功后展示成功反馈。

常见错误：

| code | message |
| --- | --- |
| `400401` | 今日剩余票数不足 |
| `400402` | 今日给该作品投票已达上限 |
| `400403` | 不能给自己的作品投票 |
| `400404` | 作品不可投票 |

### 4.7 获取抽奖资格

接口：`GET /api/v1/lottery/qualification`  
鉴权：是  
说明：获取当前用户抽奖资格和剩余次数。抽奖资格由后台手动发布。

响应 `data`：`LotteryQualification`

业务规则：

- `手有余香奖`：给别人投过票可参与抽奖，奖品数量 `10`。
- `逐梦乐园奖`：上传过作品、玩过游戏、给别人投过票可参与抽奖，奖品数量 `3`。
- 资格、次数、是否已用完都以后端返回为准。

常见 `reason`：

| 值 | 说明 |
| --- | --- |
| `qualification_not_published` | 抽奖资格暂未发布 |
| `chance_used_up` | 抽奖次数已用完 |

### 4.8 发起抽奖

接口：`POST /api/v1/lottery/draw`  
鉴权：是  
说明：消耗一次抽奖机会并返回抽奖结果。

响应 `data`：`LotteryRecord`

业务规则：

- 必须做幂等、防重和并发库存控制。
- 奖品库存扣减必须以后端事务或原子操作保证。
- 无资格或次数不足时不能抽奖。

常见错误：

| code | message |
| --- | --- |
| `400502` | 暂无抽奖资格 |
| `400503` | 抽奖次数不足 |
| `400504` | 奖品库存不足 |

### 4.9 提交领奖信息

接口：`POST /api/v1/lottery/records/{recordId}/claim`  
鉴权：是  
说明：中奖后填写或更新领奖信息。

路径参数：

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `recordId` | string | 是 | 抽奖记录 ID |

请求：

```json
{
  "claimType": "shipping",
  "receiverName": "张三",
  "receiverPhone": "13800000000",
  "receiverAddress": "上海市",
  "pickupName": "",
  "pickupPhone": "",
  "pickupEmployeeNo": "",
  "pickupRemark": ""
}
```

响应 `data`：`PrizeClaimFormData`

业务规则：

- 只有中奖记录可以提交领奖信息。
- `shipping` 必须填写 `receiverAddress`。
- `pickup` 必须填写 `pickupName`、`pickupPhone`。
- 是否允许修改领奖信息由后端状态控制。

### 4.10 获取个人中心汇总

接口：`GET /api/v1/profile/summary`  
鉴权：是  
说明：获取个人中心首页需要的用户、审核、作品和奖品汇总。

响应 `data`：`ProfileSummary`

业务规则：

- `registrationStatus` 必须来自报名资料审核状态。
- `workCount` 按当前用户作品数量统计。
- `prizeCount` 按当前用户已获得奖品数量统计。

### 4.11 创建上传策略

接口：`POST /api/v1/uploads/policy`  
鉴权：是  
说明：生成上传占位记录。当前阶段默认使用本地 `public` 存储，前端优先使用 `POST /api/v1/uploads/local` 直传；该接口保留给后续切换 OSS/MinIO 时生成对象 key 或预签名地址。

请求：

```json
{
  "usageType": "work_content"
}
```

响应 `data`：

```json
{
  "uploadUrl": "https://upload.example.com/path",
  "fileId": "file-1"
}
```

业务规则：

- 必须根据 `usageType` 限制文件类型、大小和数量。
- 作品内容文件大小限制 `20M` 以内。
- `registration_material` 用于报名资料。
- `work_cover` 用于作品封面。
- `work_content` 用于作品图片、视频、音乐等主体内容。

### 4.12 完成上传

接口：`POST /api/v1/uploads/complete`  
鉴权：是  
说明：前端完成对象存储上传后通知后端记录文件元信息。当前本地 public 存储下主要用于兼容 `policy/complete` 流程；推荐新联调使用本地直传接口。

请求：

```json
{
  "fileId": "file-1"
}
```

响应 `data`：`UploadedFileRecord`

业务规则：

- 使用 S3/MinIO 磁盘时必须校验文件是否真实存在。
- 必须记录 `owner_id`、`disk`、`path`、`url`、`mime_type`、`size`、`checksum`、`usage_type`、`is_committed`。
- `isCommitted = false` 表示已上传但尚未被报名或作品业务最终引用。
- 业务提交成功后才能将对应文件置为已提交。

### 4.13 本地直传上传

接口：`POST /api/v1/uploads/local`  
鉴权：是  
请求类型：`multipart/form-data`  
说明：当前开发和单机部署阶段推荐使用。后端接收文件后保存到 `storage/app/public/uploads/{usageType}/{date}`，并在 `uploaded_files` 表记录文件元信息。

请求参数：

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `usageType` | string | 是 | `registration_material`、`work_cover`、`work_content` |
| `file` | file | 是 | 上传文件，当前限制 `20M` |

响应 `data`：`UploadedFileRecord`

本地存储规划：

- 当前默认 `FILESYSTEM_DISK=public`。
- 文件物理路径：`backend/storage/app/public/uploads/...`。
- 访问 URL：`/storage/uploads/...`，部署时需要执行 `php artisan storage:link`。
- 文件只在业务提交成功后置为 `isCommitted=true`。
- 后续迁移 OSS/MinIO 时，保持 `uploaded_files` 表和接口字段不变，只切换 `FILESYSTEM_DISK=s3` 并启用 `policy/complete` 或预签名上传。

## 5. 后端开发需补齐的 H5 接口

以下接口当前前端未全部接入，后端规划时建议一并设计，避免后续临时补接口造成字段不一致。

### 5.1 获取当前登录用户

接口：`GET /api/v1/auth/me`  
鉴权：是  
响应 `data`：`AuthUser`

用途：

- 前端刷新页面后恢复登录态。
- token 有效性校验。

### 5.2 退出登录

接口：`POST /api/v1/auth/logout`  
鉴权：是  
响应 `data`：

```json
{
  "success": true
}
```

用途：

- 主动注销当前 token。

### 5.3 提交作品

接口：`POST /api/v1/works/submit`  
鉴权：是  
说明：提交传统作品或 AI 作品。

请求：

```json
{
  "type": "ai",
  "group": "employee",
  "title": "我的 AI 作品",
  "description": "作品说明",
  "coverFileId": "file-cover-1",
  "contentFileId": "file-content-1",
  "toolName": "ChatGPT",
  "promptText": "生成一幅像素风海报"
}
```

响应 `data`：`WorkItem`

业务规则：

- 活动结束后不可提交作品。
- 默认每个账号只能上传一幅作品。
- 报名资料审核通过后可上传多个作品。
- `contentFileId` 必须属于当前用户，且用途为 `work_content`。
- AI 作品应要求 `toolName` 和 `promptText`，传统作品可为空。
- 提交后进入 `submitted` 或 `under_review`，是否自动审核由后台配置。

### 5.4 编辑作品信息

接口：`PATCH /api/v1/works/{workId}`  
鉴权：是  
说明：修改作品标题、描述等信息。

请求：

```json
{
  "title": "新作品标题",
  "description": "新的作品说明",
  "toolName": "ChatGPT",
  "promptText": "新的提示词"
}
```

响应 `data`：`WorkItem`

业务规则：

- 只能作者本人编辑。
- 可以修改作品标题、描述等信息。
- 不能修改作品图片、视频、音乐等内容文件。
- 审核中、已锁定或活动结束后是否允许编辑由后端状态控制。

### 5.5 获取我的作品

接口：`GET /api/v1/works/mine`  
鉴权：是  
说明：个人中心或我的作品页使用。

查询参数：

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `page` | number | 否 | 页码 |
| `pageSize` | number | 否 | 每页数量 |

响应 `data`：分页 `WorkItem`

业务规则：

- 返回当前用户全部作品，包括草稿、审核中、拒绝、已发布状态。
- 前端根据 `auditStatus` 和 `publishStatus` 展示不同按钮和提示。

### 5.6 获取我的奖品

接口：`GET /api/v1/lottery/prizes/mine`  
鉴权：是  
说明：我的奖品页展示用户已获得奖品。

响应 `data`：

```json
[
  {
    "id": "prize-record-1",
    "prize": {
      "id": "prize-1",
      "name": "赛博筑梦家才艺大赛奖",
      "level": "talent_top"
    },
    "claimType": "shipping",
    "claimStatus": "submitted",
    "claimedAt": "2026-07-10T10:00:00+08:00",
    "receiverName": "张三",
    "receiverPhone": "13800000000",
    "receiverAddress": "上海市",
    "pickupName": "",
    "pickupPhone": "",
    "pickupEmployeeNo": "",
    "pickupRemark": ""
  }
]
```

业务规则：

- 只有获得奖品才显示。
- 自动奖项和抽奖奖项都应统一返回。

### 5.7 更新个人信息

接口：`PATCH /api/v1/profile`  
鉴权：是  
说明：填写或更新姓名、电话、地址等个人信息。

请求：

```json
{
  "name": "张三",
  "phone": "13800000000",
  "address": "上海市"
}
```

响应 `data`：`ProfileSummary`

业务规则：

- 电话格式后端校验。
- 地址用于奖品邮寄，不应由抽奖接口重复维护多份用户基础资料。

### 5.8 提交游戏成绩

接口：`POST /api/v1/game/records`  
鉴权：是  
说明：像素小游戏结束后提交成绩。

请求：

```json
{
  "distance": 1200,
  "score": 3600,
  "duration": 90
}
```

响应 `data`：

```json
{
  "id": "game-record-1",
  "distance": 1200,
  "score": 3600,
  "rank": 12,
  "playedAt": "2026-06-12T10:00:00+08:00"
}
```

业务规则：

- 活动结束后不可再提交游戏成绩。
- 后端应做基础防刷和异常分数校验。

### 5.9 获取游戏排行榜

接口：`GET /api/v1/game/rankings`  
鉴权：可选  
说明：展示前 30 名和自己的排名。

查询参数：

| 参数 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `limit` | number | 否 | 默认 `30` |

响应 `data`：

```json
{
  "items": [
    {
      "rank": 1,
      "userId": "user-1",
      "nickname": "玩家",
      "employeeNo": "E0001",
      "distance": 1500,
      "score": 5000
    }
  ],
  "mine": {
    "rank": 12,
    "distance": 1200,
    "score": 3600
  }
}
```

## 6. 后台管理接口建议

需求文档提到 PC 后台管理系统，但当前 `AI-开发执行手册.md` 暂不覆盖 PC 后台。本节仅作为后端数据能力预留，具体后台路由可使用 `/api/v1/admin/*`，并要求管理员鉴权。

### 6.1 员工基础信息

建议接口：

- `GET /api/v1/admin/employees`
- `POST /api/v1/admin/employees`
- `PATCH /api/v1/admin/employees/{employeeId}`
- `DELETE /api/v1/admin/employees/{employeeId}`
- `POST /api/v1/admin/employees/import`
- `GET /api/v1/admin/employees/export`

字段：

| 字段 | 说明 |
| --- | --- |
| `name` | Preferred Name |
| `preferredName` | Preferred Name，当前与 `name` 一致 |
| `employeeNo` | 员工号 |
| `email` | 邮箱 |
| `nickname` | 昵称 |
| `phone` | 电话 |
| `address` | 工作城市 |
| `workAddressCode` | 工作地址代码 |

### 6.2 员工作品信息

建议接口：

- `GET /api/v1/admin/works`
- `PATCH /api/v1/admin/works/{workId}`
- `POST /api/v1/admin/works/{workId}/approve`
- `POST /api/v1/admin/works/{workId}/reject`
- `POST /api/v1/admin/works/{workId}/adjust-votes`
- `GET /api/v1/admin/works/export`

支持：

- 搜索、筛选、排序。
- 手动增加票数。
- 审核通过、拒绝、发布、隐藏。

### 6.3 员工游戏信息

建议接口：

- `GET /api/v1/admin/game-records`
- `PATCH /api/v1/admin/game-records/{recordId}`
- `DELETE /api/v1/admin/game-records/{recordId}`
- `GET /api/v1/admin/game-records/export`

字段：

| 字段 | 说明 |
| --- | --- |
| `nickname` | 昵称 |
| `name` | 姓名 |
| `employeeNo` | 员工号 |
| `email` | 邮箱 |
| `distance` | 距离 |
| `score` | 分数 |
| `rank` | 排名 |

### 6.4 员工获奖情况

建议接口：

- `GET /api/v1/admin/prize-records`
- `PATCH /api/v1/admin/prize-records/{recordId}`
- `GET /api/v1/admin/prize-records/export`
- `POST /api/v1/admin/prize-records/calculate-final-awards`

奖项：

- `赛博筑梦家才艺大赛奖`：才艺大赛前 60 名，四个赛道各前 15 名。
- `线上小游戏奖/像素游戏王`：游戏排名前 10。
- `阳光普照奖`：未获得上述两个奖项的参与用户。
- `手有余香奖`：活动结束后抽奖获得。
- `逐梦乐园奖`：活动结束后抽奖获得。

### 6.5 线上统计

建议接口：`GET /api/v1/admin/statistics/overview`

响应 `data`：

```json
{
  "loginUserCount": 100,
  "workParticipantCount": 80,
  "workTotalCount": 120,
  "workCountsByTrack": [
    {
      "group": "employee",
      "type": "traditional",
      "count": 30
    }
  ],
  "gameParticipantCount": 60,
  "gamePlayTotalCount": 200
}
```

## 7. 关键业务规则汇总

### 7.1 登录

- 员工号和邮箱必须匹配员工基础信息表。
- 测试账号必须可配置，正式环境必须关闭或删除。
- 昵称限制特殊符号和敏感词。

### 7.2 报名与作品数量

- 默认一个账号只能上传一幅作品。
- 多孩家庭提交材料并审核通过后，可上传多个作品。
- 报名审核状态由后端控制，前端只展示。

### 7.3 作品上传与编辑

- 作品内容可以是图片、视频、音乐等。
- 文件大小 `20M` 以内。
- 可编辑标题、描述、AI 工具和提示词。
- 不允许修改已提交的作品内容文件，除非后端新增明确规则。
- 活动结束后不可上传作品和玩游戏。

### 7.4 投票

- 每人每天登录可获得 `5` 票。
- 当天用不完的票数可累计。
- 每天最多给同一作品投 `3` 票。
- 不能给自己的作品投票。
- 投票资格和剩余票数以后端为准。

### 7.5 抽奖与奖品

- 抽奖中心 `7月9日活动结束后` 开放，建议配置准确开放时间。
- `手有余香奖`：给别人投过票可抽，数量 `10`。
- `逐梦乐园奖`：上传过作品、玩过游戏、给别人投过票可抽，数量 `3`。
- 中奖后填写领奖信息。
- 活动结束后仍允许填写信息、抽奖等操作。

### 7.6 自动奖项

- `赛博筑梦家才艺大赛奖`：员工-传统、员工-AI、儿童-传统、儿童-AI 四个赛道各前 15 名，共 60 名。
- `线上小游戏奖/像素游戏王`：游戏排名前 10。
- `阳光普照奖`：未获得才艺大赛奖和游戏奖的用户。
- 自动奖项应由后端在活动结束后计算并固化记录。

## 8. 当前实现状态

当前 `backend` 已注册并通过测试的接口：

| 方法 | 路径 |
| --- | --- |
| `POST` | `/api/v1/auth/login` |
| `GET` | `/api/v1/auth/me` |
| `POST` | `/api/v1/auth/logout` |
| `GET` | `/api/v1/registration/profile` |
| `POST` | `/api/v1/registration/submit` |
| `GET` | `/api/v1/works` |
| `GET` | `/api/v1/works/mine` |
| `POST` | `/api/v1/works/submit` |
| `GET` | `/api/v1/works/{workId}` |
| `PATCH` | `/api/v1/works/{workId}` |
| `POST` | `/api/v1/votes` |
| `GET` | `/api/v1/lottery/qualification` |
| `POST` | `/api/v1/lottery/draw` |
| `POST` | `/api/v1/lottery/records/{recordId}/claim` |
| `GET` | `/api/v1/profile/summary` |
| `PATCH` | `/api/v1/profile` |
| `POST` | `/api/v1/game/records` |
| `GET` | `/api/v1/game/rankings` |
| `POST` | `/api/v1/uploads/policy` |
| `POST` | `/api/v1/uploads/complete` |
| `GET` | `/api/v1/admin/statistics/overview` |
| `GET` | `/api/v1/admin/employees` |
| `POST` | `/api/v1/admin/employees` |
| `PATCH` | `/api/v1/admin/employees/{employeeId}` |
| `DELETE` | `/api/v1/admin/employees/{employeeId}` |
| `GET` | `/api/v1/admin/employees/export` |
| `GET` | `/api/v1/admin/works` |
| `PATCH` | `/api/v1/admin/works/{workId}` |
| `POST` | `/api/v1/admin/works/{workId}/approve` |
| `POST` | `/api/v1/admin/works/{workId}/reject` |
| `POST` | `/api/v1/admin/works/{workId}/adjust-votes` |
| `GET` | `/api/v1/admin/game-records` |
| `PATCH` | `/api/v1/admin/game-records/{recordId}` |
| `DELETE` | `/api/v1/admin/game-records/{recordId}` |
| `GET` | `/api/v1/admin/prize-records` |
| `PATCH` | `/api/v1/admin/prize-records/{recordId}` |
| `POST` | `/api/v1/admin/prize-records/calculate-final-awards` |

当前后端已完成生产化基础能力：

- MySQL 表结构、模型关系、基础 Seeder。
- Laravel Sanctum Bearer token 登录态，token 存储在 `personal_access_tokens`。
- Redis cache lock 用于投票和抽奖并发控制；测试环境使用 array cache。
- 当前默认使用本地 public 存储，`uploads/local` 支持后端直传；S3/MinIO 配置保留为后续多实例或生产对象存储方案。
- 报名资料、上传文件、作品、投票、抽奖记录、领奖、游戏记录、后台统计的数据库读写。
- 后台员工、作品、游戏记录、奖品记录的基础 CRUD、作品审核、票数调整、员工 CSV 导出。
- 活动结束自动奖项计算服务与命令：`php artisan activity:calculate-final-awards`。
- 本地开发库默认数据库：`hpe_activity`。
- Seeder 默认账号：`E0001 / demo@example.com`、`E0002 / author@example.com`、管理员 `A0001 / admin@example.com`。

后续仍需补齐：

- Redis 环境可用性监控和降级告警。
- MinIO/S3 预签名 POST 表单参数、未提交文件清理任务，以及从本地 public 到对象存储的迁移脚本。
- 后台批量导入、完整导出、操作审计日志和细粒度管理员权限。
- 活动结束时间、抽奖开放时间、自动奖项计算任务的调度配置。
