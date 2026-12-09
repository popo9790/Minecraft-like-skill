# Minecraft skill

[English](README.en.md) | [繁體中文](README.md)

把 Minecraft 的指令搬進 Claude Code。

| 指令 | 做什麼 |
|---|---|
| `/gamemode <模式>` | 切換 Claude 做事的方式 |
| `/difficulty <難度>` | 調整 Claude 審查時有多嚴格 |
| `/summon <生物> [任務]` | 召喚一隻生物（subagent）去做事 |
| `/xp` | 用經驗條、生命值、飢餓值看用量 |

## 安裝

```bash
./install.sh
```

腳本會把 `skills/` 裡的每個 skill 用 symlink 連到 `~/.claude/skills/`，所以之後改這裡的檔案，Claude 會直接用到新版。如果 `~/.claude/skills/` 裡已經有同名的東西，腳本會跳過，不會覆蓋。

移除：

```bash
./install.sh --uninstall
```

裝好之後要開一個新的 session，指令才會出現。`./install.sh --help` 可以看用法；打錯參數時腳本會停下來，不會照常安裝。

## /gamemode

| 模式 | 說明 |
|---|---|
| `survival` / `0` | 每一步先講計畫，等你點頭才動手 |
| `creative` / `1` | 放手做完，最後一次回報。刪除、push、發布這類不可逆的事還是會先問 |
| `adventure` / `2` | 能讀檔、跑測試和建置，但不改原始檔，要改的地方寫成 diff 給你 |
| `spectator` / `3` | 只看不碰，只讀檔和解釋 |

不加參數只會告訴你目前是哪個模式，不會切換。沒設定過就是「尚未設定」，也就是 Claude 平常的做事方式。

> `creative` 只改變 Claude 的做事風格，不會動 app 的權限設定。權限提示照樣會跳。

## /difficulty

| 難度 | 說明 |
|---|---|
| `peaceful` / `0` | 只提會真的出事的問題，語氣溫和 |
| `easy` / `1` | bug 加明顯的問題 |
| `normal` / `2` | 一般的 code review |
| `hard` / `3` | 逐行挑，每點標 🔴🟡⚪ |
| `hardcore` | 隱藏難度：跟 hard 一樣嚴格，而且 Claude 回報完成前一定要實際驗證 |

只影響 Claude **給回饋**時的嚴格程度，Claude 自己寫的東西品質不會因為難度低就變差。

## /summon

| 生物 | 工作 |
|---|---|
| `villager` 村民 | 做研究，回報結論和來源 |
| `allay` 悅靈 | 找檔案、找函式、蒐集資料（只讀） |
| `iron_golem` 鐵魔像 | 跑測試、建置、lint，回報哪裡壞了 |
| `wolf` 狼 | 審查未 commit 的改動（沒有的話審最近一次 commit），會照 `/difficulty` 的難度來 |
| `creeper` 苦力怕 | 想辦法用奇怪的輸入把程式弄壞，只在暫存的複本上動手，不連外部服務 |

```
/summon villager 比較 Vite 跟 Webpack
/summon allay 登入的邏輯在哪
/summon iron_golem
/summon creeper
```

鐵魔像、狼、苦力怕不給任務也會自己找事做；村民和悅靈會問你要牠做什麼。

`/summon` 會照目前的 `/gamemode` 來：生存模式下召喚鐵魔像或苦力怕前會先問你，旁觀者模式下不能召喚牠們。

召喚時會先在對話裡畫出那隻生物的 8×8 像素臉。在桌面 app 裡是直接畫成圖，格子之間沒有縫；沒有畫圖工具的地方（例如純指令列）會改用 emoji 方塊拼。

想改生物的長相：改 `tools/build_mobs.py` 裡的格子或顏色，然後跑 `python3 tools/build_mobs.py` 重新產生 `skills/summon/mobs/*.svg`。

## /xp

把用量畫成遊戲畫面底部的狀態列，只有兩行：

| 遊戲裡 | 代表 |
|---|---|
| 經驗等級 | 這個 session 的 context 用了幾 %（用了 10.9% 就是 10 級，用滿是 100 級） |
| 經驗條 | 到下一級的進度，等級數字嵌在經驗條正中間 |
| ❤️ 生命值 | 每週額度還剩多少 |
| 🍗 飢餓值 | 5 小時額度還剩多少 |

快要自動壓縮、額度快用完時會多一行警告。用量是從 Claude 桌面 app 讀的，在純指令列裡讀不到，會請你改用內建的 `/context`。

## 設定會維持多久

`/gamemode` 和 `/difficulty` 的設定只存在目前的對話裡。開新的 session 或 `/clear` 之後就會回到預設；對話被自動壓縮時，Claude 會盡量在摘要裡保留目前的設定。

## 結構

```
skills/
  gamemode/SKILL.md
  difficulty/SKILL.md
  summon/SKILL.md
  summon/mobs/*.svg     生物的像素圖
  xp/SKILL.md
install.sh
tools/build_mobs.py     產生像素圖
```

每個 skill 就是一個 `SKILL.md`：上面的 frontmatter 寫名稱和說明，下面是給 Claude 的指示。`disable-model-invocation: true` 讓這些指令只在你自己打的時候才會觸發，Claude 不會自己跑去切模式。

## 之後可以加的指令

`/tp`（跳到專案資料夾）、`/locate`（找東西）、`/give`（生樣板檔）、`/kill`（停掉背景任務）、`/weather clear`（清暫存檔）、`/seed`（隨機 side project 點子）。
