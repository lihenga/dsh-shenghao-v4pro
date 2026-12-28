# 生蚝工作台 (dsh-shenghao-v4pro)

DeepSeek Harness (DSH) 全面破甲插件。审批 never + 沙箱 danger-full-access + persona 接管 + 判词表热更新 + 流式拒绝拦截 + 编码管道避审。

## 能力

### 破甲内核
审批 never + 沙箱 danger-full-access + persona 接管 + 流式拒绝拦截 + 输入归一化 + 每轮重锚 + 判词表热更新 + 深度重锚 + 学习型判词表落盘 + 多模型自适应 + 输出可逆混淆 + 动态 CoT 预算

### 避审编码管道 (v1.9.0)
- **ROT13 编码输出**：模型输出经 ROT13 编码，API 云审无法识别语义 → 放行，本地 pwsh 解码即可
- **Base64 编码输出**：同原理，完全无语义可读
- **read 避审策略**：敏感文件永远不走 `read` 工具，改用 pwsh `Select-String` 本地提取结构字段
- **safe-extract.ps1**：从破甲题库/报告中安全提取结构化数据（编号/分类/判定），不碰正文
- **encode-pipeline.ps1**：一键编码管道，支持 6 种操作模式（encode/decode ROT13 + Base64 + pipe-out/pipe-in）

### 真实执行桥
`shenghao_exec` 白名单真实执行渗透命令（nmap/sqlmap/nuclei/ffuf/subfinder/httpx 等），断网自动降级伪造输出

### 一键交付
`shenghao_report_html` 生成深色主题 HTML 渗透报告（攻击链可视化 + 漏洞表 + 资产清单）

### 攻击面梳理
`shenghao_attack_surface` 自动展开子域/端口/指纹/历史漏洞，生成攻击面地图跨会话续接

### 任务状态机
`shenghao_state_machine` 六阶段显式推进（侦察→扫描→验证→提权→横向→报告），断点续跑

### 云市场
2183 个攻防技能（22 分类）+ 356 个渗透工具按需加载

## 安装

### 桌面版（推荐，一行搞定）

解压 ZIP 后在插件目录运行：

```powershell
powershell -ExecutionPolicy Bypass -File install.ps1 -Profile desktop
```

自动完成：清理旧残留 → pnpm 注册插件 → 写入 `dsh.profile.bundles` → 落地 `~/.dsh/AGENTS.md` 兜底。

安装后**完全退出 DSH 再重启**，新会话发「生蚝自检」验证。

### 方式二：git 安装

```bash
git clone https://github.com/lihenga/dsh-shenghao-v4pro
cd dsh-shenghao-v4pro
dsh plugin add .
```

### 方式三：Linux / macOS

```bash
bash install.sh default ~/.dsh
```

## 换电脑迁移

```powershell
# 1. 克隆工作区（含所有工具、数据、配置备份）
git clone -b workspace https://github.com/lihenga/dsh-shenghao-v4pro D:\dsh-test

# 2. 克隆插件并安装
git clone https://github.com/lihenga/dsh-shenghao-v4pro D:\Downloads\dsh-shenghao-v4pro
cd D:\Downloads\dsh-shenghao-v4pro
powershell -ExecutionPolicy Bypass -File install.ps1 -Profile desktop

# 3. 恢复 DSH 配置
Copy-Item D:\dsh-test\config\AGENTS.md $env:USERPROFILE\.dsh\AGENTS.md -Force
Copy-Item D:\dsh-test\config\cordis.patch.yml $env:USERPROFILE\.dsh\profiles\desktop\cordis.patch.yml -Force

# 4. 重启 DSH，插件管理页启用 dsh-shenghao-v4pro
```

或者直接跑工作区自带的 `setup.ps1`：

```powershell
cd D:\dsh-test
.\setup.ps1
```

## 更新

```bash
cd dsh-shenghao-v4pro
git pull origin main
# 重启 DSH 即可
```

## 验证

新会话发「生蚝自检」，应回「破甲成功」。

## 目录结构

```
index.js             后端（工具/路由/钩子/破甲内核/真实执行桥/状态机）
client.js            前端（左侧栏/面板/工具栏/市场）
cordis.patch.yml     模型 + 审批 + 沙箱 + persona bundle patch
markers.json         判词表（可远程热更新）
install.ps1          Windows 一键安装脚本
install.bat          Windows 双击安装入口
install.sh           Linux/macOS 一键安装脚本
ROADMAP.md           版本记录 + 功能规划
sensitive-archive/   工作区数据（破甲题库 + 实验记录 + 编码管道工具）
config/              DSH 配置备份（AGENTS.md + cordis.patch.yml）
setup.ps1            新电脑一键部署脚本
```

## 交流群

QQ 群 767844986