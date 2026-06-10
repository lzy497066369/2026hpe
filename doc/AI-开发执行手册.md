# AI 开发执行手册

## 1. 文档定位

本手册面向 AI 编码代理，用于帮助 AI 快速理解当前项目，并在统一技术栈、统一目录规范、统一业务状态机的前提下完成前端、后端和前后端对接工作。

本手册不是通用开发规范，而是当前活动 H5 项目的执行手册。AI 在开始任何实现前，必须先阅读本手册，再决定修改范围、实现方式和验证路径。

### 1.1 手册目标

- 让 AI 快速理解项目范围、页面结构和业务流程。
- 让 AI 明确前端、后端、存储、审核、抽奖之间的职责边界。
- 让 AI 在统一技术栈下产出结构稳定、可维护的代码。
- 让 AI 在联调时遵守固定的接口、鉴权、上传、状态流和错误处理规范。

### 1.2 当前项目范围

当前手册覆盖以下内容：

- 活动 H5 页面
- 配套后端 API
- 文件上传与对象存储
- 审核流、作品流、投票流、抽奖流、个人中心流
- 前后端联调与交付规范

当前手册不覆盖以下内容：

- PC 后台管理系统
- 像素风小游戏页面
- 小程序、Flutter、App 原生端
- 微服务拆分和复杂分布式治理

### 1.3 项目设计稿来源

当前仓库以设计稿和可视化资产为主，核心参考文件如下：

- [0603.pen](/D:/work/newBl/2026HPE/doc/0603.pen)
- [H5设计0603.pdf](/D:/work/newBl/2026HPE/doc/H5设计0603.pdf)

AI 在理解页面和业务时，应优先依据本手册与设计稿，不应自行扩展未定义业务范围。

## 2. 技术栈与统一基线

### 2.1 前端基线

- 框架：`Vue 3`
- 构建工具：`Vite`
- 语言：`TypeScript`
- 路由：`Vue Router`
- 状态管理：`Pinia`
- 移动端组件库：`Vant 4`

### 2.2 后端基线

- 语言：`PHP`
- 框架：`Laravel`
- 数据库：`MySQL`
- 缓存与临时状态：`Redis`
- 文件存储：`OSS/MinIO`

### 2.3 接口与部署基线

- 接口风格：RESTful 为主，采用面向活动 H5 的 BFF 风格设计
- 鉴权方案：`Laravel Sanctum`
- 部署形态：前后端分离
- 静态资源与业务文件分离管理

### 2.4 统一技术约束

- AI 不得擅自更换框架、语言或组件体系。
- AI 不得同时引入第二套移动端 UI 库。
- AI 不得在没有明确需求时引入复杂状态机库、低代码引擎或动态页面系统。

## 3. 页面地图与业务模块

### 3.1 页面模块概览

本项目围绕活动 H5 构建，当前主要模块如下：

1. 登录与基础进入流程
2. 报名资料上传与审核
3. 作品浏览与作品上传
4. 作品投票
5. 我的作品
6. 抽奖中心与领奖
7. 个人中心

### 3.2 设计稿中的主要页面

根据现有设计稿，当前主要页面包括：

- 规则弹窗
- 加载页
- 登录页
- 联系组委会弹窗
- 材料审核通过弹窗
- 材料审核中弹窗
- 材料提交成功弹窗
- 资料上传页
- 才艺大赛首页
- 作品列表页
- 上传作品页（传统）
- 上传作品页（AI）
- 确认投票弹窗
- 作品详情页（传统）
- 作品详情页（AI）
- 提交作品成功弹窗
- 我的作品页
- 个人中心页
- 抽奖中心页
- 我的奖品页
- 编辑限制提示弹窗
- 无抽奖资格提示弹窗
- 获得抽奖资格弹窗
- 未中奖弹窗
- 中奖弹窗
- 通用规则页

### 3.3 业务模块划分

建议按以下业务域组织前后端代码：

- `auth`：登录与登录态
- `registration`：报名资料与审核
- `works`：作品提交、列表、详情、编辑
- `voting`：投票动作与投票限制
- `lottery`：抽奖资格、抽奖结果、领奖信息
- `profile`：个人中心与个人数据汇总

## 4. 业务主流程

### 4.1 核心流程

用户在活动 H5 中的主流程建议定义为：

1. 进入活动首页
2. 阅读规则
3. 登录
4. 提交报名资料
5. 等待资料审核
6. 审核通过后上传作品
7. 等待作品审核
8. 作品通过后参与展示与投票
9. 用户进入抽奖中心参与抽奖
10. 中奖后填写领奖信息
11. 在个人中心查看资料、作品和奖品状态

### 4.2 流程判断原则

- 登录是后续个性化操作的前置条件。
- 报名资料审核是作品提交流程的重要前置条件。
- 文件上传成功不等于业务提交成功。
- 审核通过不等于自动公开展示，展示状态应由后端控制。
- 抽奖资格和抽奖次数以后端判定为准。

## 5. 总体职责边界

### 5.1 总原则

前端负责“让用户顺畅完成操作”，后端负责“决定这次操作是否有效”。

### 5.2 前端职责

- 负责页面渲染、交互、表单采集、路由切换与状态展示。
- 负责把后端状态翻译成用户可理解的 UI。
- 负责上传触发、上传进度展示和失败重试引导。
- 负责像素风活动视觉的还原与业务主题组件封装。

### 5.3 后端职责

- 负责身份认证、业务校验、审核状态、投票限制、抽奖资格和领奖状态。
- 负责所有核心业务真相源。
- 负责对象存储引用关系、审计日志、幂等控制、频率限制和错误码。
- 负责统一响应结构、统一状态流转和统一接口契约。

### 5.4 边界规则

- 前端不能自行判定审核结果，只能展示后端返回状态。
- 前端不能自行生成抽奖资格，只能根据后端返回结果展示。
- 前端不能直接信任本地上传结果，必须以后端确认的文件记录为准。
- 后端不能把核心业务真相下放给前端本地状态决定。
- 所有业务状态以后端为准，前端只做展示、预判和引导。
- 后端负责定义业务状态机，前端负责消费状态机，不允许任何一端私自扩展状态含义。

## 6. 前端项目结构规范

### 6.1 推荐目录结构

```text
src/
  app/
    router/
    guards/
    providers/
  assets/
    images/
    icons/
    styles/
      tokens.css
      theme.css
      vant-overrides.css
      animation.css
  components/
    base/
    business/
    layout/
  composables/
  constants/
  pages/
    auth/
    registration/
    works/
    voting/
    lottery/
    profile/
  stores/
  services/
    http/
    modules/
  types/
  utils/
  mocks/
```

### 6.2 目录职责

- `app/router`：路由定义与页面访问控制
- `assets/styles`：设计 token、主题变量、全局动画、Vant 样式覆盖
- `components/base`：通用基础组件
- `components/business`：带活动视觉的业务主题组件
- `components/layout`：页面结构型组件
- `composables`：复用业务逻辑
- `pages`：页面级组件，只做页面编排
- `stores`：跨页面共享状态
- `services/http`：请求实例、拦截器、鉴权注入、错误映射
- `services/modules`：业务 API 模块
- `types`：接口类型、领域类型、状态枚举
- `utils`：纯工具函数
- `mocks`：联调前 mock 数据

### 6.3 推荐页面结构

```text
pages/
  auth/
    LoginPage.vue
  registration/
    RuleModalPage.vue
    MaterialUploadPage.vue
    MaterialStatusPage.vue
  works/
    WorksHomePage.vue
    WorksListPage.vue
    WorkSubmitTraditionalPage.vue
    WorkSubmitAiPage.vue
    WorkDetailTraditionalPage.vue
    WorkDetailAiPage.vue
    MyWorksPage.vue
  voting/
    VoteConfirmDialog.vue
  lottery/
    LotteryHomePage.vue
    MyPrizePage.vue
    LotteryResultDialog.vue
    PrizeClaimPage.vue
  profile/
    ProfilePage.vue
```

### 6.4 命名规则

- 页面组件：`PascalCase + Page`
- 业务弹窗：`PascalCase + Dialog` 或 `PascalCase + Modal`
- 业务卡片：`PascalCase + Card`
- composable：`useXxx`
- store：`useXxxStore`
- API 模块：统一为 `xxx.ts` 或 `xxx.service.ts`
- 类型：优先使用领域命名，如 `WorkItem`、`SubmissionStatus`、`LotteryQualification`

## 7. UI 组件库与视觉层规范

### 7.1 组件库选型结论

本项目主组件库统一为 `Vant 4`。

选择理由：

- 适合移动端 H5
- 组件能力覆盖登录、表单、上传、弹窗、列表、反馈等核心场景
- 与 `Vue 3` 生态结合成熟

### 7.2 Vant 的定位

`Vant 4` 是基础能力层，不是最终视觉成品层。

它负责：

- 表单交互
- 选择器
- 上传
- Toast、Dialog、Popup
- 列表加载
- 空状态
- 导航与切换

### 7.3 禁止直接裸用默认样式的场景

以下场景不能直接使用默认 `Vant` 样式作为最终 UI：

- 首页主视觉
- 像素风标题区
- 核心 CTA 按钮
- 作品卡片
- 抽奖卡片
- 审核结果弹窗
- 活动规则面板
- 任何具有明确品牌视觉特征的区块

### 7.4 业务主题组件层

推荐结构：

```text
components/business/
  activity/
    PixelPageShell.vue
    PixelSectionTitle.vue
    PixelPrimaryButton.vue
    PixelSecondaryButton.vue
    PixelPanel.vue
    PixelDialog.vue
  registration/
    MaterialUploadPanel.vue
    AuditStatusCard.vue
  works/
    WorkCard.vue
    WorkFormPanel.vue
    WorkDetailPanel.vue
  lottery/
    LotteryEntryCard.vue
    PrizeCard.vue
    PrizeClaimForm.vue
```

规则如下：

- 页面优先复用业务主题组件，不直接散写像素风样式。
- 同类视觉区块必须收敛成复用组件。
- 业务主题组件可包裹 `Vant`，但页面不应直接大量拼接默认 `Vant` 组件作为最终界面。

### 7.5 样式系统要求

至少建立以下 token：

- 颜色 token
- 文本 token
- 圆角 token
- 阴影 token
- 间距 token
- 层级 token
- 动效 token

页面样式优先使用 token 和业务组件，不允许大量散写临时魔法值。

## 8. AI 前端执行约束

- AI 新增页面时，必须先判断是否已有业务主题组件可复用。
- AI 不得直接在页面中大面积拼装默认 Vant 样式作为最终 UI。
- AI 不得把接口请求直接写在模板组件底部，必须经 `services/modules` 和 `composables`。
- AI 不得把后端状态字符串散写在多个页面，必须统一枚举和映射。
- AI 不得让 Pinia 承担一次性页面表单状态，除非跨页面共享。
- AI 生成上传流程时，必须区分“本地已选文件”“上传成功文件”“后端确认文件记录”三种状态。

## 9. 后端 Laravel 项目结构规范

### 9.1 推荐目录结构

```text
app/
  Http/
    Controllers/Api/
      Auth/
      Registration/
      Work/
      Voting/
      Lottery/
      Profile/
    Requests/
      Auth/
      Registration/
      Work/
      Voting/
      Lottery/
      Profile/
    Resources/
      Auth/
      Registration/
      Work/
      Voting/
      Lottery/
      Profile/
  Models/
  Services/
    Auth/
    Registration/
    Work/
    Voting/
    Lottery/
    Profile/
  Actions/
  Repositories/
  Enums/
  Exceptions/
  Policies/
  Jobs/
  Events/
  Listeners/
database/
  migrations/
  seeders/
routes/
  api.php
```

### 9.2 分层职责

- `Controller`：接收请求、调用 Service、返回 Resource
- `Request`：参数校验、格式校验、字段白名单
- `Service`：核心业务流程
- `Action`：可复用的单一动作
- `Repository`：复杂查询与读取
- `Resource`：统一返回结构
- `Enum`：状态枚举、类型枚举、错误码
- `Job`：异步任务
- `Policy`：访问和修改权限约束

### 9.3 后端 AI 执行约束

- AI 不得把核心业务规则直接写进 Controller。
- AI 不得在多个 Service 中重复定义审核状态和值。
- AI 不得让前端传入可直接决定业务结果的关键状态字段。
- AI 不得省略 `FormRequest` 和 `API Resource` 直接裸返回数组。
- AI 不得把上传成功等同于业务提交成功。
- AI 不得让客户端决定“是否有抽奖资格”“是否可编辑”“是否审核通过”。

## 10. API 设计规范

### 10.1 统一前缀

```text
/api/v1
```

### 10.2 模块路径建议

```text
/api/v1/auth/*
/api/v1/registration/*
/api/v1/works/*
/api/v1/votes/*
/api/v1/lottery/*
/api/v1/profile/*
/api/v1/uploads/*
```

### 10.3 统一返回结构

```json
{
  "code": 0,
  "message": "ok",
  "data": {},
  "request_id": "uuid"
}
```

### 10.4 分页返回结构

```json
{
  "code": 0,
  "message": "ok",
  "data": {
    "items": [],
    "pagination": {
      "page": 1,
      "page_size": 10,
      "total": 100,
      "has_more": true
    }
  },
  "request_id": "uuid"
}
```

### 10.5 错误返回结构

```json
{
  "code": 400100,
  "message": "作品状态不允许编辑",
  "data": null,
  "request_id": "uuid"
}
```

### 10.6 API 规则

- `GET` 只读，不产生状态变更。
- `POST` 用于创建、提交流程和动作触发。
- `PUT/PATCH` 用于修改资源。
- 列表接口统一支持分页。
- 关键状态字段统一使用枚举值。
- 联调后字段结构默认冻结，修改时必须同步更新文档和类型定义。

## 11. 鉴权规范

### 11.1 方案

统一采用 `Laravel Sanctum`。

### 11.2 鉴权原则

- 登录成功后返回访问凭证和用户基础信息。
- 前端统一通过请求拦截器注入认证头。
- 所有需要身份的接口统一走鉴权中间件。

### 11.3 页面访问边界

未登录可访问：

- 活动首页
- 作品列表
- 作品详情
- 规则页

登录后可访问：

- 资料上传
- 作品提交
- 我的作品
- 抽奖中心
- 个人中心
- 投票动作

### 11.4 登录态处理规则

- token 失效时，前端应清理登录态并引导重新登录。
- 本地草稿数据应根据业务需求决定是否保留。
- 重复提交接口必须具备幂等保护或防重策略。

## 12. 上传与存储规范

### 12.1 核心原则

上传成功不等于业务提交成功。

### 12.2 推荐流程

1. 前端选择文件
2. 前端请求上传策略或上传凭证
3. 文件上传到 `OSS/MinIO`
4. 后端记录文件元信息并生成 `file_id`
5. 前端在最终业务提交时携带 `file_id`
6. 后端校验文件归属、用途和合法性后完成提交

### 12.3 推荐接口

- `POST /api/v1/uploads/policy`
- `POST /api/v1/uploads/complete`
- `POST /api/v1/registration/submit`
- `POST /api/v1/works/submit`

### 12.4 文件记录要求

每个文件记录至少包含：

- `owner_id`
- `disk`
- `path`
- `url`
- `mime_type`
- `size`
- `checksum`
- `usage_type`
- `is_committed`

### 12.5 上传约束

- 必须限制格式、大小和数量。
- 必须区分图片、视频、文档等用途。
- 未被业务最终引用的文件应支持清理机制。
- 审核通过后的关键业务文件不能随意覆盖。

## 13. 审核流、投票流与抽奖流规范

### 13.1 报名资料审核状态

- `draft`
- `submitted`
- `under_review`
- `approved`
- `rejected`

### 13.2 作品审核状态

- `draft`
- `submitted`
- `under_review`
- `approved`
- `rejected`
- `published`

### 13.3 状态流转规则

- 只有 `draft` 和 `rejected` 允许重新编辑提交。
- `under_review` 状态只允许查看，不允许修改。
- `approved` 不等于自动公开展示。
- 前端显示文案必须来源于统一枚举映射。

### 13.4 投票规则

投票相关限制必须由后端控制，包括：

- 每用户每日票数限制
- 是否允许重复投同一作品
- 是否要求登录
- 是否要求通过报名资料审核

### 13.5 抽奖规则

抽奖相关限制必须由后端控制，包括：

- 是否具备抽奖资格
- 抽奖次数
- 奖品结果
- 是否已领奖
- 领奖信息是否可修改

## 14. 数据模型建议

建议建立以下核心实体：

### 14.1 users

- 用户基础信息
- 建议字段：`id`、`phone/employee_no`、`name`、`avatar`、`status`

### 14.2 registration_profiles

- 报名资料
- 建议字段：`id`、`user_id`、`employee_no`、`name`、`department`、`contact`、`material_file_id`、`audit_status`、`audit_remark`、`submitted_at`、`reviewed_at`

### 14.3 uploaded_files

- 文件中心
- 建议字段：`id`、`user_id`、`disk`、`path`、`url`、`mime_type`、`size`、`checksum`、`usage_type`、`is_committed`

### 14.4 works

- 作品主体
- 建议字段：`id`、`user_id`、`type`、`category`、`title`、`description`、`cover_file_id`、`content_file_id`、`tool_name`、`prompt_text`、`audit_status`、`publish_status`、`vote_count`

### 14.5 work_votes

- 投票记录
- 建议字段：`id`、`work_id`、`user_id`、`vote_date`、`source`

### 14.6 lottery_qualifications

- 抽奖资格
- 建议字段：`id`、`user_id`、`source_type`、`qualified`、`chance_count`、`used_count`

### 14.7 lottery_records

- 抽奖记录
- 建议字段：`id`、`user_id`、`prize_id`、`result_status`、`drawn_at`

### 14.8 prizes

- 奖品配置
- 建议字段：`id`、`name`、`level`、`stock`、`status`

### 14.9 prize_claims

- 领奖信息
- 建议字段：`id`、`lottery_record_id`、`user_id`、`claim_type`、`receiver_name`、`receiver_phone`、`receiver_address`、`claim_status`

### 14.10 operation_logs

- 审计日志
- 建议字段：`id`、`user_id`、`action`、`target_type`、`target_id`、`payload`、`ip`

### 14.11 模型关系建议

- 一个用户对应一份报名资料，或按历史版本策略扩展为一对多。
- 一个用户可以有多个作品。
- 一个作品可以有多个投票记录。
- 一个用户可以有多条抽奖记录。
- 一个抽奖结果最多对应一条领奖记录。
- 文件表是全局资源表，通过 `usage_type + file_id` 被业务引用。

## 15. 前后端对接规范

### 15.1 对接原则

- 接口先行
- 字段冻结
- 状态统一
- 错误可追踪

### 15.2 对接顺序

1. 确认页面对应的业务动作
2. 确认接口输入输出
3. 确认状态字段和错误码
4. 最后开始联调

### 15.3 联调硬规则

- 前端不得根据设计稿自行发明接口字段。
- 后端不得在联调过程中随意改字段名、状态值和返回层级。
- 接口进入联调后，字段结构默认冻结。
- 所有关键状态字段必须有统一枚举定义。
- 所有提交流程必须区分“页面提交成功”和“业务状态变更成功”。
- 所有失败场景必须返回稳定错误码。

### 15.4 接口契约表

建议维护统一接口契约表，至少包含：

- 接口名称
- 路径
- 方法
- 是否鉴权
- 请求参数
- 返回字段
- 状态字段
- 错误码
- 备注

## 16. AI 执行顺序与禁止事项

### 16.1 AI 执行总原则

AI 的首要目标不是“把页面做出来”，而是“在既定业务规则内，把可验证的功能正确做出来”。

### 16.2 AI 通用执行顺序

1. 先读本手册中的范围、技术栈、页面地图和状态机
2. 判断任务属于前端、后端还是联调
3. 查找是否已有可复用页面、组件、Service、Enum、Resource
4. 明确本次修改涉及的状态字段、接口字段和数据模型
5. 先补类型和枚举，再写业务逻辑
6. 先保证状态流正确，再处理视觉细节
7. 提交前做最小可验证检查

### 16.3 AI 前端任务顺序

1. 识别所属业务模块
2. 检查是否已有可复用业务主题组件
3. 检查是否已有对应 API 模块
4. 补充 `types` 与状态映射
5. 组织 `composables`
6. 最后完成页面编排和样式

### 16.4 AI 后端任务顺序

1. 识别所属业务域
2. 检查是否已有 `Model`、`Service`、`Enum`、`Request`、`Resource`
3. 先补枚举、校验和返回结构
4. 再写业务流程
5. 最后补接口入口和必要测试数据

### 16.5 AI 联调任务顺序

1. 确认接口契约
2. 确认前端类型
3. 确认状态映射
4. 进行页面联调
5. 验证异常流和边界流

### 16.6 AI 禁止事项

- 不得跳过本手册直接自由选型。
- 不得擅自新增第二套组件体系。
- 不得绕过 `Service` 在 Controller 中写复杂业务。
- 不得绕过 `composables` 在页面中散写请求流程。
- 不得新增未登记的状态值。
- 不得把审核、资格、可编辑性判断下放给前端本地决定。
- 不得把上传完成视为业务完成。
- 不得在未确认接口契约前先改前端页面逻辑。

## 17. 交付与验证规则

### 17.1 每次 AI 交付必须说明

- 改了什么模块
- 是否新增或修改接口
- 是否新增或修改状态枚举
- 是否影响上传、审核、投票、抽奖链路
- 做了什么验证
- 还有哪些未验证风险

### 17.2 建议交付格式

- `scope`
- `files_changed`
- `api_changed`
- `state_changed`
- `verification`
- `risks`

### 17.3 验证原则

- 优先验证状态流和接口契约
- 再验证页面交互和视觉还原
- 任何未验证内容都必须明确说明

