# Three.js 真实 3D 跑酷实施计划

## 目标

把当前 `/game/play` 的 DOM/CSS 伪透视跑酷升级为 Three.js WebGL 真 3D 跑酷，同时保留现有业务主线：

- 保留：跑酷、得分、距离、生命、道具状态、结算页、排行榜、后端成绩同步。
- 替换：赛道、角色、障碍物、道具、深度透视渲染方式。
- 不改：`/game/result`、`/game/rank` 的路由和接口链路，除非接入时发现必须修正。

## 文件范围

- 新增 `frontend/src/composables/game/useThreeRunnerGame.ts`
  - 负责 Three.js 场景、相机、灯光、真实 Z 轴运动、障碍/道具 Mesh、碰撞、得分状态。
  - 对外暴露和旧 `usePixelRunnerGame.ts` 接近的 API，降低页面改动风险。
- 修改 `frontend/src/pages/game/GamePlayPage.vue`
  - 保留 HUD、音效、触控/键盘、结束同步逻辑。
  - 用 `canvasHost` 挂载 Three.js renderer。
  - 移除旧 DOM 赛道、DOM 道具、DOM 玩家渲染。
- 修改 `frontend/package.json`、`frontend/package-lock.json`
  - 增加 `three` 依赖。

## 组件/逻辑边界

- `GamePlayPage.vue`
  - 页面编排层：背景、HUD、状态展示、输入事件、音效、结束跳转。
  - 不直接操作 Three.js 对象。
- `useThreeRunnerGame.ts`
  - 游戏引擎层：创建/销毁 renderer，维护动画循环，生成实体，更新 Mesh 位置，碰撞判定。
  - 暴露只读状态和明确动作：`mount()`、`destroy()`、`moveLeft()`、`moveRight()`、`moveToLane()`、`requestManualFinish()`。

## Three.js 第一版效果

- 使用 `PerspectiveCamera`，相机位于玩家后上方，朝赛道远端看。
- 使用真实 3D 坐标：
  - X 轴：三车道。
  - Y 轴：高度。
  - Z 轴：赛道纵深，障碍/道具从远处向玩家移动。
- 场景包含：
  - 蓝色科技风天空/雾效。
  - 真实 3D 赛道平面、边缘护栏、车道线。
  - 组合几何体角色，带跑动摆动和状态光环。
  - 障碍物使用不同 3D 几何组合区分油桶、单车、路障墩、铁皮箱。
  - 道具使用纹理 Sprite/发光材质，保留现有图片识别度。
  - `HemisphereLight`、`DirectionalLight`、点光源和阴影。

## 玩法规则

- 三车道左右移动。
- 分数：沿用旧逻辑 `distancePx / 3 + bonusScore`。
- 距离：沿用旧逻辑 `distancePx / 30`。
- 生命：默认 3 次碰撞机会。
- 道具：
  - 星光碎片：加分。
  - 霓虹护盾：短时间免伤。
  - 疾风跑鞋：短时间加速，撞障碍转为加分。
  - 续命徽章：抵消一次伤害。
  - 磁力手环：吸附星光碎片。
- 游戏结束：
  - 手动结束或生命耗尽触发 `finish` 事件。
  - 页面继续调用 `activityStore.completeGameRound()` 和 `activityStore.syncGameRecord()`。

## 验证清单

1. `npm run typecheck`
   - 通过 Vue/TS 类型检查。
2. `npm run build`
   - 能成功生产构建。
3. 浏览器访问 `/#/game/play`
   - 能看到真实 3D 赛道和角色。
   - 左右滑动/方向键可以切换车道。
   - 障碍、道具从远处沿 Z 轴驶来。
   - 收集道具有音效和分数变化。
   - 撞障碍扣生命，生命为 0 后跳转结算页。
   - 结算页仍展示本局成绩并同步排行榜。

## 风险和处理

- 移动端 WebGL 性能风险：第一版控制 Mesh 数量，实体离场立即销毁，renderer 使用 `powerPreference: 'high-performance'`。
- 资源贴图路径风险：道具图片通过 Vite import 进入 TextureLoader，失败时使用发光几何体兜底。
- 依赖安装风险：当前项目同时存在 `package-lock.json` 和 `yarn.lock`，本项目脚本更偏 npm，本次只更新 npm 锁文件，不主动改 yarn 锁。
