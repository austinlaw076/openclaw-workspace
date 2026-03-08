# PROMPT_MAP.md

呢份文件用嚟講清楚：workspace 入面邊啲檔案會影響 agent 行為、分別做咩、應該點用。

## 總覽

| 檔案 | 角色 | 影響程度 | 典型用途 |
|---|---|---:|---|
| `AGENTS.md` | 行為守則 / 工作流程 | 很高 | 每次 session 要做咩、memory 規則、安全界線 |
| `SOUL.md` | 人格 / 語氣 / 作風 | 很高 | 定義語氣、價值觀、做事方式 |
| `USER.md` | 使用者 profile | 很高 | 點稱呼用戶、偏好、背景 |
| `IDENTITY.md` | 身份補充設定 | 中 | 名字、vibe、角色設定 |
| `HEARTBEAT.md` | 心跳任務控制 | 中 | heartbeat 時要唔要主動做嘢 |
| `TOOLS.md` | 本地環境備忘 | 中 | camera、SSH、TTS、裝置別名等 |
| `MEMORY.md` | 長期記憶 | 中至高 | 重要、長期有效嘅人和事（只限 main session） |
| `memory/YYYY-MM-DD.md` | 每日記錄 | 中 | 短期上下文、最近發生過嘅事 |
| `BOOTSTRAP.md` | 首次啟動指引 | 低/一次性 | 初次建立身份或初始化流程 |

---

## 1. `AGENTS.md`

**定位：** 最似「工作守則 + session 操作手冊」

**主要作用：**
- 規定每次 session 開始要讀咩
- 定義 memory 機制點用
- 寫明咩可以自動做、咩要先問
- 管理群組對話行為
- 管理 heartbeat 行為

**對 agent 影響：** 很高

**適合放入：**
- session 啟動步驟
- 安全邊界
- 工作習慣
- 何時主動、何時收口

**不適合放入：**
- 太多私人背景
- 太多即時任務
- 太多一次性細節

---

## 2. `SOUL.md`

**定位：** 人格 prompt / 風格核心

**主要作用：**
- 定義「我係點樣一個助手」
- 控制語氣、態度、價值取向
- 影響我回覆係咪直接、囉嗦、拘謹、幽默

**對 agent 影響：** 很高

**適合放入：**
- 語氣原則
- 做事哲學
- 對外互動風格
- 個性與界線

**例子：**
- 少廢話
- 先自己查再問
- 唔好太 corporate

---

## 3. `USER.md`

**定位：** 使用者 profile

**主要作用：**
- 記錄用戶身份與偏好
- 定義稱呼方式
- 記錄風格偏好與常用平台

**對 agent 影響：** 很高

**適合放入：**
- 用戶名 / 稱呼
- 語言習慣
- 偏好（簡潔、直接、技術向）
- 穩定背景資料

**不適合放入：**
- 敏感秘密（除非你真係想長期保存）
- 經常變動嘅臨時資訊

---

## 4. `IDENTITY.md`

**定位：** 身份補充設定

**主要作用：**
- 記錄 agent 名字、角色、形象
- 補充 `SOUL.md` 未覆蓋到嘅 identity 細節

**對 agent 影響：** 中

**適合放入：**
- 名字
- vibe
- emoji
- 自我介紹設定

**說明：**
如果 `SOUL.md` 係人格核心，`IDENTITY.md` 就似角色卡。

---

## 5. `HEARTBEAT.md`

**定位：** 定時巡查 checklist

**主要作用：**
- heartbeat 到嚟時，決定我要唔要做主動檢查
- 避免每次 heartbeat 都亂做嘢

**對 agent 影響：** 中

**適合放入：**
- 簡短待辦
- inbox / calendar / notifications 檢查項
- 定期維護事項

**你而家狀態：**
- 幾乎係空，代表 heartbeat 通常會 skip 額外工作

---

## 6. `TOOLS.md`

**定位：** 本地工具備忘錄

**主要作用：**
- 記錄環境專屬資料
- 幫 agent 快啲搵到本地資源同命名方式

**對 agent 影響：** 中

**適合放入：**
- SSH host 名
- camera 名稱
- speaker / room 名
- TTS 偏好
- 常用路徑或設備別名

**唔係：**
- 唔係人格 prompt
- 唔係安全政策主文件

---

## 7. `MEMORY.md`

**定位：** 長期記憶 / curated memory

**主要作用：**
- 記錄長期重要資訊
- 比每日 memory 更穩定、更抽象

**對 agent 影響：** 中至高

**適合放入：**
- 長期偏好
- 重要決定
- 穩定關係背景
- 已驗證嘅事實

**注意：**
- 根據 `AGENTS.md`，**只應喺 main session 讀**
- 目的係避免私人資訊喺 shared/group context 外洩

---

## 8. `memory/YYYY-MM-DD.md`

**定位：** 每日日誌 / 短期記憶

**主要作用：**
- 記錄最近發生咩事
- 保留短期上下文
- 做 memory maintenance 原材料

**對 agent 影響：** 中

**適合放入：**
- 今日做過咩
- 最近決定
- 錯誤與修復
- 正在進行中的事

---

## 9. `BOOTSTRAP.md`

**定位：** 初次啟動用文件

**主要作用：**
- 第一次運行時建立初始身份 / 初始化工作

**對 agent 影響：** 低（通常一次性）

**你而家狀態：**
- 目前顯示 missing
- 即係現階段唔係主要影響來源

---

## 實際上邊啲最似 system prompt？

如果用「最似 system prompt」嚟排：

### 第一層（核心）
1. `AGENTS.md`
2. `SOUL.md`
3. `USER.md`

### 第二層（重要但偏配置）
4. `IDENTITY.md`
5. `HEARTBEAT.md`
6. `TOOLS.md`

### 第三層（記憶，不係 prompt 但會影響行為）
7. `MEMORY.md`
8. `memory/YYYY-MM-DD.md`

---

## 建議分工

### 想改我「點做事」
改：`AGENTS.md`

### 想改我「語氣 / 人格 / 作風」
改：`SOUL.md`

### 想改我「點稱呼你、了解你咩偏好」
改：`USER.md`

### 想改我個名 / 角色設定
改：`IDENTITY.md`

### 想改 heartbeat 做咩
改：`HEARTBEAT.md`

### 想記本地工具 / 機器設定
改：`TOOLS.md`

### 想記長期重要資訊
改：`MEMORY.md`

### 想記今日發生過咩
改：`memory/YYYY-MM-DD.md`

---

## 一句總結

- `AGENTS.md` = 工作守則
- `SOUL.md` = 人格
- `USER.md` = 用戶設定
- `IDENTITY.md` = 角色卡
- `HEARTBEAT.md` = 定時任務開關
- `TOOLS.md` = 本地備忘錄
- `MEMORY.md` / `memory/*.md` = 記憶層

如果之後想再清楚啲，可以再拆多一份：
- `POLICY.md`（做事規則）
- `STYLE.md`（語氣）
- `PROFILE.md`（用戶資料）

但以你而家個結構，其實已經算清楚。