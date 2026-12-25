# 像素编辑部 · Pixel Press

**面向新媒体运营者的 macOS 多 Agent 创作工作室。**

输入一个选题，在像素办公室里跟进选题、策划、撰稿、配图与审核，最后带走一份 Markdown 稿件和一组按页码排列的 PNG。

[![macOS](https://img.shields.io/badge/platform-macOS-1f2937?logo=apple&logoColor=white)](#快速开始)
[![Swift](https://img.shields.io/badge/Swift-toolchain-F05138?logo=swift&logoColor=white)](Source/main.swift)
[![WebKit](https://img.shields.io/badge/UI-WebKit-6C4CF1)](Source/index.html)
[![Agents](https://img.shields.io/badge/agents-6-10B981)](Source/index.html)

**小红书 · 微信公众号 · 抖音 · 视频号 · 哔哩哔哩**

[界面预览](#界面预览) · [核心能力](#为什么是-pixel-press) · [快速开始](#快速开始) · [模型设置](#模型设置) · [图文工作台](#图文工作台) · [常见问题](#常见问题)

## 界面预览

![像素编辑部主界面：左侧是创作任务与像素办公室，右侧是六个岗位的交付稿](docs/studio.png)

*选题研究阶段。右侧点击岗位可查看已交付内容；示例中的影视线索仍待核实。*

## 为什么是 Pixel Press

- **不是一个万能 Prompt，而是一条可检查的流水线。** 六个岗位各有明确职责和交付物，从选题到发布素材依次交接。
- **AI 可以返工，人可以接管。** 支持从任意岗位重跑、随时取消、手动修稿；主编退回后最多自动返工两轮。
- **交付的不是一段聊天记录。** 导出带岗位署名和审核记录的 Markdown，以及最多 12 页、按页码排序的 PNG 图册。
- **先研究，再动笔。** 「情报与风格」支持 Codex 联网检索热点、按平台分析并保存个人写作风格，也能为当前项目整理参考资料。
- **本地优先。** 项目、版本和图片保存在本机，API Key 可选择存入 macOS 钥匙串；模型请求直接发往你配置的服务。

## 一次完整创作会经历什么

支持**小红书、微信公众号、抖音、视频号、哔哩哔哩**，以及图文笔记、60 秒短视频、3 分钟视频和长文章。应用内置 AI 科普方向的写作提示，小红书和公众号有单独的写作规则；其他领域建议在任务里明确目标读者、信息来源和期望语气。

以「同一段会议记录，怎样让 AI 整理成可执行的待办」为例，一次创作会经过六个岗位：

| 阶段 | 岗位 | 主要产出 |
| --- | --- | --- |
| 01 选题 | 小栗 · 选题编辑 | 受众痛点、三个切入角度与推荐 |
| 02 策划 | 阿策 · 内容策划 | 核心观点、开场钩子、内容结构与节奏 |
| 03 撰稿 | 墨墨 · 主笔 | 适配平台和篇幅的正文或口播稿 |
| 04 视觉 | 桃子 · 视觉导演 | 封面文字、构图、分镜或配图清单 |
| 05 审核 | 老周 · 主编 | 事实核查、风险标注、修订全文与画面调整 |
| 06 运营 | 可可 · 运营编辑 | 标题、简介、标签与评论区互动问题 |

![总监分工、文案与视觉协作、事实核查、退稿与交付流程](docs/workflow.png)

*从总监分工到审核交付的协作流程。*

协作方式：

- **总监分工**：总监根据任务选择「图文并行」或「先文后图」，再向各岗位下达具体指令。
- **审核返工**：主编可以把稿件退回主笔或视觉导演，最多自动返工两轮；仍未通过时，流程停在人工处理环节。每轮返工都会重新调用模型，可能产生额外费用。
- **人工干预**：运行中可随时取消，已完成的稿件会保留；修改某一岗的交付后，可从下一岗继续生成；也可以在交付中心点击「从此岗重跑」。
- **核查方式**：默认只对照已有资料，不联网；联网核查需要在「总监工作台」手动开启，会向 Codex 发送任务、初稿和视觉方案。

应用**不会自动发布**到任何平台。发布前请人工复核事实、引文、价格、日期和素材授权。

## 快速开始

### 环境要求

- macOS，已安装 Xcode 或 Xcode Command Line Tools（确保终端可以运行 `swiftc` 和 `codesign`）
- 正式生成需要配置至少一个模型服务：Codex CLI、DeepSeek API 或 Gemini API
- 不需要 Node.js、Python 或额外包管理器

### 从源码构建

下载或克隆仓库，在仓库根目录执行：

```bash
git clone https://github.com/miettekitty-rgb/pixel-press.git
cd pixel-press
bash Source/build.sh
open "像素编辑部.app"
```

`Source/build.sh` 会编译 `Source/main.swift`、复制 `Source/index.html` 到应用资源目录，并完成本地签名。当前只提供源码构建方式，没有 Apple 公证的安装包。

### 第一次运行：先看离线演示

1. 打开应用后，确认顶部状态为「● 离线演示」。
2. 输入一个选题，选择平台和体裁，点击「开始创作」。
3. 在右侧切换岗位查看交付稿，试一下「导出 Markdown」。
4. 需要正式生成时，打开「模型设置」，取消勾选「离线演示」，配置模型并先点「测试连接」。

可以试试这段示例任务：

> 给第一次使用 AI 的职场新人写一篇小红书图文笔记。用虚构的会议记录示范怎样提取负责人、截止时间和下一步动作。附一段可复制的提示词，提醒读者把未明确的日期标为待确认。

> [!NOTE]
> 离线演示的主流程使用固定样稿，不调用模型。但热点检索、样文分析、AI 填页和 Gemini 绘图是独立的联网操作，即使在演示模式下也可能消耗额度。

## 模型设置

在「模型设置」中，可以分别为三类任务选择服务：

| 路由 | 默认服务 | 说明 |
| --- | --- | --- |
| 简单任务 · 选题与运营 | DeepSeek | 负责小栗和可可的文字任务 |
| 复杂任务 · 策划、主笔与主编 | Codex CLI | 负责阿策、墨墨、老周的核心写作与审核 |
| 视觉导演 | Codex CLI | 负责桃子的视觉方案，也可切换为其他文字模型 |

| 服务 | 使用方式 | 准备工作 |
| --- | --- | --- |
| Codex CLI | 负责默认复杂任务、视觉导演和联网检索 | 在本机安装并登录 Codex CLI |
| DeepSeek | 默认负责选题与运营文案 | 填写自己的 API Key，可选择存入 macOS 钥匙串 |
| Gemini | 可选文字模型，以及 Gemini 绘图 | 填写 Gemini API Key；绘图模型可在图文工作台修改 |

补充说明：

- 只有 Codex CLI 时，可以把「简单任务」「复杂任务」「视觉导演」全部切换为 Codex。Gemini 绘图是独立能力，仍需单独配置 Gemini 密钥。
- 界面中的默认模型为 DeepSeek `deepseek-flash`、Gemini `gemini-2.5-flash`、绘图 `gemini-3.1-flash-image`，都可以改成自己账号可用的模型 ID。
- 密钥输入框留空时会读取钥匙串；临时输入的密钥只对当前会话有效。
- 「测试连接」会发送一条简短请求，可能消耗少量额度。
- 正式运行会把任务和前序稿件发送给所选服务，可能产生费用。请不要填写客户隐私或未公开资料。

应用按以下位置查找 Codex CLI；如果显示「未找到 Codex CLI」，请先安装并登录，或把可执行文件放到其中一个位置：

```text
/Applications/ChatGPT.app/Contents/Resources/codex-cli/CodexCLI.app/Contents/MacOS/codex
/opt/homebrew/bin/codex
/usr/local/bin/codex
```

## 图文工作台

「图文海报」是一个所见即所得的图册编辑器，适合把长文拆成可发布的小红书或公众号图片：

- **最多 12 页**：支持新增、复制、前移、移除和恢复移除页。
- **3 套主题**：极光紫、琥珀金、冰川蓝。
- **7 种版式**：公众号横封面、公众号竖海报、小红书封面、步骤卡、提示词卡、蓝底项目日推、双栏流程图解。
- **内容填充**：支持「用运营稿填本页」、AI 填本页、导入本地图片并调整位置和缩放，以及用 Gemini 生成当前页插画。
- **导出**：可以导出当前页 PNG，也可以批量导出全部页面。批量导出会在你选择的目录下新建 `像素编辑部-XXXXXXXX` 文件夹，并按 `01.png`、`02.png` 的顺序写入。

AI 填页使用复杂任务路由的模型；Gemini 绘图会单独调用绘图模型，两者都可能产生费用。

## 本地数据与隐私

| 数据 | 保存位置 | 说明 |
| --- | --- | --- |
| 项目、版本、风格规则、图册配置 | 本机 WebKit 存储（`localStorage`） | 自动保存；每个项目保留最近 10 个版本 |
| 项目图片与导入素材 | `~/Library/Application Support/PixelPress/Assets` | 文件名使用随机 UUID |
| API Key | macOS 钥匙串（可选） | 点击「存入钥匙串」后持久保存；未存入时仅当前会话有效 |
| 模型调用 | 从本机直接发往所选服务 | 没有自建云端后端；持久化数据只保存在本机 |

关于数据发送与版本：

- 正式创作会向所选服务发送任务、目标读者、项目知识库、风格规则和前序稿件。
- 联网核查会发送待核查的稿件；样文分析只在点击「分析样文」时发送粘贴的样文；AI 填页和绘图会发送当前页资料或提示词。
- 恢复历史版本时会创建一个新副本，不会覆盖当前项目。重要稿件仍建议及时导出 Markdown 或自行备份素材目录。
- 模型用量按项目统计：记录请求次数、成功次数和服务返回的 Token；服务未返回 Token 时不会估算。该统计不等同于服务商账单，调用费用由使用者自己的账号承担。

## 项目结构

```text
pixel-press/
├── Source/
│   ├── main.swift       # macOS 窗口、WebKit 桥接、模型请求、钥匙串与文件导出
│   ├── index.html       # 全部界面与前端逻辑：Agent 调度、像素办公室、图册编辑
│   └── build.sh         # 编译、组装 .app 并进行本地签名
├── docs/
│   ├── studio.png       # 主界面截图
│   └── workflow.png     # 协作流程图
├── .gitignore
└── README.md
```

没有前端构建步骤，也没有第三方运行时依赖：

- **`Source/main.swift`** 负责原生外壳：创建 `WKWebView` 窗口、处理前端桥接消息、调用 Codex CLI、请求 DeepSeek/Gemini、读写钥匙串、保存 PNG 与 Markdown。
- **`Source/index.html`** 是一个自包含的页面，维护六个 Agent 的工作流、项目管理、图文工作台和像素办公室画布。
- **`Source/build.sh`** 使用本机 Swift 工具链编译，产物生成在仓库根目录的 `像素编辑部.app`，已被 `.gitignore` 忽略。

修改界面后重新执行 `bash Source/build.sh` 即可；修改原生桥接或模型请求时，请同步检查前端调用参数。

## 常见问题

<details>
<summary><strong>构建时提示 swiftc: command not found 或找不到 SDK</strong></summary>

安装 Xcode 或 Xcode Command Line Tools，然后重新打开终端：

```bash
xcode-select --install
swiftc --version
bash Source/build.sh
```

如果已经安装 Xcode 但命令行工具仍指向旧路径，可以用 `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer` 切换。
</details>

<details>
<summary><strong>提示「未找到 Codex CLI」或 Codex 执行失败</strong></summary>

先确认本机已安装 Codex CLI 并完成登录，再检查上文列出的三个可执行文件路径。也可以在「模型设置」里点「测试连接」，确认当前路由是否可用。
</details>

<details>
<summary><strong>显示「总监工作台 · 中断」或提示缺少 DeepSeek 密钥</strong></summary>

打开「总监工作台」查看最后一条进度记录，再检查各岗位使用的模型、密钥和网络。缺少 DeepSeek 密钥时，可以填写密钥，或把简单任务模型切换为 Codex，然后从失败的岗位重跑。
</details>

<details>
<summary><strong>请求失败，提示 429 / 502 / 503 / 504</strong></summary>

应用遇到这几种状态码时会等待 2 秒自动重试一次。仍然失败时，请稍后再试、检查服务额度，或切换到其他可用模型。其他错误请优先检查密钥、模型 ID、网络和账号额度。
</details>

<details>
<summary><strong>Gemini 绘图没有返回图像</strong></summary>

确认 Gemini 密钥可用、绘图模型 ID 正确，并检查提示词和账号额度。如果仍然没有返回图像，可以换一个绘图模型后再试。
</details>

<details>
<summary><strong>首次打开应用时被 macOS 拦截</strong></summary>

构建脚本只进行本地签名，不包含 Apple 公证。如果系统拦截，可在「系统设置 → 隐私与安全性」中按需放行由本机构建的 `像素编辑部.app`。
</details>

<details>
<summary><strong>为什么热点检索的结果不是实时榜单？</strong></summary>

「情报与风格」里的热点检索会按关键词和时间范围调用 Codex 联网搜索；「项目参考与爆点研究」中的内置案例是静态样本，用于提炼结构，不代表实时榜单。公开报道、价格、日期和互动数字都需要回到原始来源核实。
</details>

## 参与贡献

遇到问题或有改进建议，欢迎提交 [Issue](https://github.com/miettekitty-rgb/pixel-press/issues)；也欢迎直接提交 Pull Request，并在描述中说明改动目的和验证方式。

## 许可证

当前仓库暂未附带 `LICENSE` 文件。如需复用、修改、分发或商业使用其中的代码和素材，请先联系维护者确认授权。
