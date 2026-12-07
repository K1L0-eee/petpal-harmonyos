# 宠小伴 PetPal · HarmonyOS Next 端 AI 宠物助手与自动化测试套件

> 基于 **HarmonyOS Next (ArkTS)** 构建的智能宠物助手应用（39 个核心业务源文件、`pages / data / common / ui` 分层架构），配套 **表单等价类/边界值单测、AI 接口 Mock 与异常兜底回归、防密钥泄露门禁与 GitHub Actions CI**。

---

## 1. 分层架构概览

| 目录 | 职责说明 | 核心文件 |
| :--- | :--- | :--- |
| `entry/src/main/ets/pages/` | 页面视图与交互逻辑（首页、AI 咨询、宠物档案、健康记录、附近服务、登录注册） | `Main.ets`、`Login.ets`、`Register.ets`、`HealthRecords.ets`、`MyPets.ets` |
| `entry/src/main/ets/data/` | 业务单例 Manager（账号/用户/宠物/聊天记录）、Preferences 持久化与 AI 客户端 | `AuthManager.ets`、`UserManager.ets`、`PetManager.ets`、`DeepSeekClient.ets` |
| `entry/src/main/ets/common/` | 通用工具与表单正则校验器 | `ValidationUtils.ets`、`Router.ets`、`ToastUtil.ets`、`PhotoPickerUtil.ets` |
| `entry/src/main/ets/ui/` | 主题色板与公共 UI 组件 | `Buttons.ets`、`SvgIcon.ets`、`Color.ets` |
| `entry/src/test/` | 鸿蒙原生 `@ohos/hypium` 本地单元测试 | `LocalUnit.test.ets` |
| `tests/` | 零依赖 Node 24 自动化回归测试与密钥安全扫描门禁（直接加载真实 `.ets` 源码） | `validation.test.mjs`、`deepseek_client.test.mjs`、`security_scan.test.mjs` |

---

## 2. 质量保障与自动化测试亮点

| 测试维度 | 对应目标 | 覆盖内容与工程细节 |
| :--- | :--- | :--- |
| **表单边界与正则校验** | [ValidationUtils.ets](entry/src/main/ets/common/ValidationUtils.ets) | 运用**等价类划分 & 边界值分析**，覆盖手机号（空值/10位/11位/12位/非法号段/非数字）、密码（5/6/20/21位/纯数字/纯字母/首尾空格）、二次确认一致性、昵称（全空格/20/21字符）、邮箱（选填留空/非法格式）共 **36 条用例** |
| **AI 接口 Mock 与兜底** | [DeepSeekClient.ets](entry/src/main/ets/data/DeepSeekClient.ets) | 离线注入 Mock `http` 覆盖：**未配置 Key 阻断请求**、`HTTP 200` 校验 `system prompt` 组装、**`HTTP 429` 限流 / `HTTP 500` 兜底**、空 `choices`、脏 JSON、网络超时异常，并修复 `HttpRequest.destroy()` 资源泄漏 |
| **密钥防泄露门禁** | [security_scan.test.mjs](tests/security_scan.test.mjs) | 递归扫描全仓 `.ets / .ts / .mjs / .json / .md / .yml` 文件，强制拦截任何硬编码 `sk-...` 或真实 Bearer Token；Key 改由 `DeepSeekClient.setApiKey()` 运行时注入 |
| **双侧 CI 门禁** | [.github/workflows/ci.yml](.github/workflows/ci.yml) | 本地 `.githooks/pre-commit` 提交前拦截 + GitHub Actions `ubuntu-latest` 全自动跑通全套测试与安全扫描 |

---

## 3. 快速运行测试

无需额外安装第三方依赖，只需 Node.js 24+（直接剥离类型并运行真实 `.ets` 源码）：

```powershell
# 运行全部自动化单测、AI Mock 测试与安全扫描
node --test tests/validation.test.mjs tests/deepseek_client.test.mjs tests/security_scan.test.mjs
```

> 如需在 DevEco Studio 真机/模拟器联调 AI 咨询功能，请在本地启动入口调用 `DeepSeekClient.setApiKey('<你的本地测试 Key>')`，**切勿将密钥硬编码提交至 Git 仓库**。
