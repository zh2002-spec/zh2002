# 國語生字互動遊戲（雲端版）部署說明

資料夾內容：
- index.html：網站本體（原本的畫面與功能完全保留，只改了帳號與儲存的程式）
- config.js：你要填的雲端設定（只有兩行）
- supabase/schema.sql：資料庫與安全規則（RLS）
- netlify.toml：Netlify 設定（可忽略）

## 步驟 1：建立 Supabase 專案（約 5 分鐘）
1. 到 https://supabase.com 用 Google 或 Email 註冊，按 New project（名稱隨意，Region 選 Northeast Asia (Tokyo) 或 Singapore，設一組資料庫密碼並保存）。
2. 專案建好後，左邊 SQL Editor → New query → 把 supabase/schema.sql 全部貼上 → Run。看到 Success 即可。
3. 左邊 Authentication → Sign In / Providers → Email：
   - 確認 Email 已啟用
   - **關閉「Confirm email」**（很重要，否則老師無法註冊）
4. 左邊 Project Settings → API，複製「Project URL」與「anon public」key。

## 步驟 2：填設定
用記事本打開 config.js，把 YOUR_SUPABASE_URL 和 YOUR_SUPABASE_ANON_KEY 換成剛才複製的值，存檔。
（只能貼 anon public key，絕對不要貼 service_role key。）

## 步驟 3：上線取得固定網址（Netlify，免費）
1. 到 https://app.netlify.com/drop 註冊／登入。
2. 把整個專案資料夾拖進頁面，等幾秒就會得到 https://xxxx.netlify.app 網址。
3. （可選）Site settings → Change site name 改成好記的名字。
4. 之後更新網站：Deploys → 把新的資料夾再拖進去，網址不變，所有老師立即使用新版。

## 步驟 4：搬移舊資料（只需做一次）
舊資料存在「原本使用的那台電腦、那個瀏覽器、那個網址」的 localStorage。
1. 如果舊網站就在某個固定網址：把新版放在同一個網址後，用原本那台電腦登入原帳號。
2. 登入時會跳出確認視窗：按「確定」會先自動下載備份檔（.json），再把資料搬到雲端；本機資料不會被清除；重複登入不會重複匯入（以資料夾 id 合併）。
3. 搬完後，在平板或別台電腦用同一組帳號密碼登入即可看到全部資料。

**若網址不同**：請告訴我，我再加「匯出／匯入備份檔」按鈕。

## 老師怎麼註冊
不需要管理員。老師開啟網址 → 點帳號按鈕 → 輸入新的帳號名稱、4 位數密碼、安全問題與答案 → 按「登入 / 建立」就會建立自己的帳號與獨立題庫。

## 管理
- 查看／刪除老師：Supabase → Authentication → Users；資料在 Table Editor。
- 老師自己也可在網站內「刪除帳號」。
- 免費方案暫停：Supabase 免費專案若 7 天沒有任何使用會被暫停，登入 Dashboard 按 Restore 即可（資料不會消失）。
- 建議定期在 Supabase 的 Database → Backups 或匯出資料表備份。
