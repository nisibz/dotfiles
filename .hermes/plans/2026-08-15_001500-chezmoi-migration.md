# Dotfiles → chezmoi Migration Plan

> **For Hermes:** Use subagent-driven-development skill to implement this plan task-by-task.

**Goal:** แทนที่ bootstrap.sh + manual `ln -s` ด้วย chezmoi เพื่อให้เครื่องใหม่ (mac / arch / ubuntu) setup ได้ด้วยคำสั่งเดียว และไฟล์ทุกอย่างถูกจัดการ/ตรวจสอบ diff ได้ด้วยเครื่องมือเดียว

**Architecture:** แปลง repo `~/.dotfiles` ให้เป็น chezmoi source state โดยตรง (root ของ repo = chezmoi source dir) ใช้ template `run_once_` script ติดตั้ง packages ตาม OS (darwin / arch / ubuntu) ผ่าน `{{ .chezmoi.os }}` และ `{{ .chezmoi.osRelease.id }}` ไฟล์ home ทั้งหมด deploy เป็นไฟล์จริง (copy) ไม่ใช่ symlink

**Tech Stack:** chezmoi, git, Bash/Brewfile, pacman/yay/apt/brew

---

## Current context / สิ่งที่ตรวจแล้ว (2026-08-15)

- Repo: `git@github.com:nisibz/dotfiles.git`, branch `main`, มี uncommitted changes: `.config/nvim/lazy-lock.json`, `.config/nvim/lazyvim.json`
- Tracked 505 ไฟล์: `.agents/` 447, `.config/` 30, `.claude/` 21, `MYNT/` 2, `silakka54/` 1, รวม `bootstrap.sh`, `.zshrc`, `.gitconfig`, `.env.example`
- `bootstrap.sh` ล้าหลัง: ลง Oh My Zsh ทั้งที่ `.zshrc` ปัจจุบันใช้ zinit (self-install อยู่ใน zshrc แล้ว บรรทัด 69–72), รองรับแค่ apt, symlink แค่ `.zshrc`/`.gitconfig`/`nvim`
- บนเครื่องนี้ (Ubuntu 26.04) ผู้ใช้ symlink มือ: `~/.zshrc`, `~/.gitconfig`, `~/.agents`, `~/.config/nvim`, `~/.config/gitconfig`, `~/.config/starship.toml`
- **Drift (สำคัญ ต้องตัดสินใจก่อน Task 8):**
  - `~/.config/opencode` (dir จริง): มี `node_modules/`, `package.json`, `package-lock.json`, `herdr-agent-state.js`, `.gitignore` เพิ่ม; ใน repo มี `AGENTS.md`, `agents/observer.md`, `plugins/image-hook.js` ที่ live ไม่มี
  - `~/.config/ghostty` (dir จริง): มีแค่ `config.ghostty`; ใน repo มี `config` + `themes/`
  - `~/.config/herdr` (dir จริง): มี runtime junk (socket/log/session.json) + `config.toml`
- Branch เก่า `origin/chezmoi-setup` (124 commits, fork จากจุดเก่า): มี layout `chezmoi/` subdir + pkglist ของ arch — ใช้เป็นแรงบันดาลใจได้ แต่ **อย่า merge/reuse** (ตกยุค เช่น ยังใช้ .tmux.conf + zinit แบบเก่า)
- `~/.env` (secrets) ถูก source จาก `.zshrc` — ต้องอยู่นอกการจัดการของ chezmoi เสมอ
- `.gitconfig` ใช้ `delta` + includeIf work gitconfig ที่ `~/Documents/works/`

## Proposed approach

chezmoi เหมาะที่สุดเพราะ: (1) จัดการไฟล์เอง ไม่ต้อง `ln -s` มือ, (2) template แยกตาม OS ได้ — ตอบโจทย์ mac/arch/ubuntu, (3) `run_once_` scripts ลง packages อัตโนมัติ, (4) บนเครื่องใหม่คำสั่งเดียวจบ: `chezmoi init --apply git@github.com:nisibz/dotfiles.git`

การเปลี่ยน workflow ที่ต้องยอมรับ: จากนี้ไปแก้ config ด้วยการแก้ใน source dir (`~/.dotfiles`) แล้ว `chezmoi apply` (หรือ `chezmoi edit <file>` / `chezmoi re-add`) — ไม่ใช่ symlink แล้ว ข้อดีคือ `chezmoi diff` บอกทุกครั้งว่าเครื่องไหนคลาดเคลื่อนจาก repo

---

## Task 1: Commit งานที่ค้าง + สร้าง branch

**Files:** ไม่แก้ไฟล์ แค่ git

**Steps:**
```bash
cd ~/.dotfiles
git add .config/nvim/lazy-lock.json .config/nvim/lazyvim.json
git commit -m "chore(nvim): sync lazy-lock and lazyvim settings"
git checkout -b chezmoi-v2
```
**Verify:** `git status` สะอาด, `git branch --show-current` = `chezmoi-v2`

## Task 2: ย้ายไฟล์เข้า chezmoi source-state naming (git mv เพื่อรักษา history)

**Files:** rename ทั้งหมดตามตาราง

| ปัจจุบัน | ใหม่ |
|---|---|
| `.zshrc` | `dot_zshrc` |
| `.gitconfig` | `dot_gitconfig` |
| `.agents/` | `dot_agents/` |
| `.claude/` | `dot_claude/` |
| `.config/nvim/` | `dot_config/nvim/` |
| `.config/ghostty/` | `dot_config/ghostty/` |
| `.config/tmux/` | `dot_config/tmux/` |
| `.config/starship.toml` | `dot_config/starship.toml` |
| `.config/gitconfig/` | `dot_config/gitconfig/` |
| `.config/herdr/config.toml` | `dot_config/herdr/config.toml` |
| `.config/opencode/` (เฉพาะไฟล์ที่เลือก ดู Task 4) | `dot_config/opencode/` |

**Steps:**
```bash
cd ~/.dotfiles
git mv .zshrc dot_zshrc
git mv .gitconfig dot_gitconfig
git mv .agents dot_agents
git mv .claude dot_claude
mkdir -p dot_config
git mv .config/nvim dot_config/nvim
git mv .config/ghostty dot_config/ghostty
git mv .config/tmux dot_config/tmux
git mv .config/starship.toml dot_config/starship.toml
git mv .config/gitconfig dot_config/gitconfig
mkdir -p dot_config/herdr
git mv .config/herdr/config.toml dot_config/herdr/config.toml
git mv .config/opencode dot_config/opencode   # ชั่วคราว — prune ใน Task 4
git commit -m "refactor: restructure repo as chezmoi source state"
```
**Verify:** `git ls-files | grep -v '^dot_' ` เหลือแค่ non-target files (README, MYNT, silakka54, bootstrap.sh, .env.example)

## Task 3: `.chezmoiignore` — สั่งให้ chezmoi ไม่แตะ non-target files

**Files:** Create `.chezmoiignore`

chezmoi ตีความไฟล์ทุกอย่างใน source dir เป็น target ใน home — ไฟล์เหล่านี้อยู่ใน repo เพื่อเก็บข้อมูลเท่านั้น:
```
README.md
bootstrap.sh
.env.example
MYNT/
silakka54/
Brewfile
```
**Verify:** `chezmoi managed` (หลังติดตั้งใน Task 6) ไม่มีรายการเหล่านี้

## Task 4: Prune opencode + แก้ drift (ต้องมีการตัดสินใจของเจ้าของ — ถามก่อนทำ)

**Files:** Modify `dot_config/opencode/`, `dot_config/ghostty/`

- opencode: คงไว้เฉพาะไฟล์ config จริง: `opencode.json`, `tui.json`, `AGENTS.md`, `agents/observer.md`, `plugins/image-hook.js` — ลบ node_modules/package*.json ออกจาก git ถ้าติดมา (live เครื่องนี้ไม่มี AGENTS.md/observer.md/image-hook.js แล้ว — **ถาม user ว่าเอาเวอร์ชันไหน**)
- ghostty: **ถาม user** — live มี `config.ghostty` (เหมือนถูกปิดไว้) ใน repo มี `config` + `themes/`
- herdr: เก็บแค่ `config.toml` (ทำแล้วใน Task 2)
- **Secrets:** ยืนยันว่า `dot_claude/profiles/` มีแค่ `.env.example` — ห้ามมี `.env.*` จริงใน git (`git ls-files dot_claude | grep -i env`)
**Verify:** `git ls-files dot_config/opencode` ไม่มี node_modules/package-lock

## Task 5: เขียน run_once install script + Brewfile

**Files:**
- Create `run_once_before_10-packages.sh.tmpl`
- Create `Brewfile` (darwin)

```bash
#!/bin/bash
# run_once_before_10-packages.sh.tmpl
set -euo pipefail

COMMON="git zsh neovim starship eza tmux btop lazygit"

{{ if eq .chezmoi.os "darwin" -}}
brew bundle --file="{{ .chezmoi.sourceDir }}/Brewfile"
{{ else if eq .chezmoi.os "linux" -}}
  {{ if eq .chezmoi.osRelease.id "arch" -}}
sudo pacman -S --needed --noconfirm $COMMON delta nvm
# AUR (ถ้ามี yay): yay -S --needed lazydocker
  {{ else if eq .chezmoi.osRelease.id "ubuntu" -}}
sudo apt update
sudo apt install -y $COMMON git-delta
# nvm ไม่มีใน apt — ติดตั้งด้วย curl script ถ้ายังไม่มี:
[ -s "$HOME/.nvm/nvm.sh" ] || curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/master/install.sh | bash
  {{ end -}}
{{ end -}}

# ตั้ง default shell เป็น zsh (ถ้ายังไม่ใช่)
[ "$SHELL" = "$(command -v zsh)" ] || sudo chsh -s "$(command -v zsh)" "$USER" || true
```
Brewfile:
```ruby
brew "git", "starship", "neovim", "eza", "tmux", "btop", "lazygit", "git-delta", "nvm"
cask "ghostty"   # optional — ถาม user
```
**Verify:** `bash -n run_once_before_10-packages.sh.tmpl` (syntax), `chmod +x` ก่อน commit — chezmoi รัน script เฉพาะที่ set executable bit
**หมายเหตุ:** ใช้ `run_once_before_` เพื่อให้ packages พร้อมก่อนไฟล์ config ลง zinit จะ self-install เองตอนเปิด zsh ครั้งแรก (ไม่ต้องมี script สำหรับ zinit/OMZ อีกต่อไป)

## Task 6: ติดตั้ง chezmoi บนเครื่องนี้ + ชี้ sourceDir ที่ ~/.dotfiles

**Steps:**
```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b $HOME/.local/bin
mkdir -p ~/.config/chezmoi
cat > ~/.config/chezmoi/chezmoi.toml <<'EOF'
sourceDir = "/home/nantachai/.dotfiles"
EOF
~/.local/bin/chezmoi doctor
```
**Verify:** `chezmoi doctor` ไม่มี error เกี่ยวกับ sourceDir / git

## Task 7: ถอด symlinks เก่า + apply

**Steps:**
```bash
# ถอดเฉพาะ symlink ที่ชี้เข้า ~/.dotfiles (ตรวจก่อนลบ)
for l in ~/.zshrc ~/.gitconfig ~/.agents ~/.claude ~/.config/nvim ~/.config/gitconfig ~/.config/starship.toml; do
  [ -L "$l" ] && [ "$(readlink "$l")" = "$HOME/.dotfiles/"* ] && rm "$l" && echo "removed $l"
done
chezmoi diff          # ดูก่อน — ควรเห็น changes ทั้งหมดที่จะเขียน
chezmoi apply --exclude scripts   # รอบแรก: เฉพาะไฟล์ ยังไม่ติด packages (เครื่องนี้มีอยู่แล้ว)
```
**Verify:**
- `chezmoi diff` = ว่าง
- `ls -la ~/.zshrc` เป็นไฟล์จริงไม่ใช่ symlink
- `zsh -ic 'exit'` ไม่ error, เปิด nvim ได้, `starship` prompt ทำงาน
- `chezmoi managed | wc -l` ตรงกับจำนวนไฟล์ที่คาด

## Task 8: ทดสอบบน environment จำลอง (กันพลาดข้ามเครื่อง)

**Steps:** สร้าง container ลอง flow "เครื่องใหม่" จริง:
```bash
docker run --rm -it -v ~/.dotfiles:/repo:ro archlinux/bash bash -lc '
  pacman -Sy --noconfirm chezmoi git sudo
  useradd -m test && su test
  chezmoi init --apply /repo   # จะลน packages ผ่าน pacman — ยืนยัน template branch arch ทำงาน
'
# ทำซ้ำกับ ubuntu:24.04 image (branch apt) ถ้าเวลาอนุญาต
```
**Verify:** ไม่มี template error (`{{ }}` render ผิดจะขึ้น error ตอน apply), ไฟล์ลงครบ, script รันผ่าน
**ถ้า Docker ไม่สะดวก:** อย่างน้อย `chezmoi apply --dry-run` แยก per-OS ด้วย `chezmoi execute-template` ทดสอบเงื่อนไข template

## Task 9: ลบ bootstrap.sh + เขียน README ใหม่

**Files:** Delete `bootstrap.sh`, rewrite `README.md`

README ต้องมี onboarding แบบนี้:
```bash
# เครื่องใหม่ (mac/arch/ubuntu):
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b $HOME/.local/bin
chezmoi init --apply git@github.com:nisibz/dotfiles.git
# จากนั้น: แก้ config ด้วย chezmoi edit/apply, ดูความต่างด้วย chezmoi diff
```
**Verify:** `grep -r "bootstrap.sh" README.md` ไม่เจอ

## Task 10: Commit + push + cleanup

**Steps:**
```bash
git add -A && git commit -m "feat: migrate to chezmoi for cross-platform dotfiles management"
git push -u origin chezmoi-v2
# เปิด PR → merge เข้า main
# ถาม user เรื่องลบ branch เก่า: git push origin --delete chezmoi-setup
```
**Verify:** บนเครื่องนี้ `git -C ~/.dotfiles pull` แล้ว `chezmoi diff` ยังว่าง

## Task 11: เครื่องอื่น (mac / arch)

```bash
# ครั้งเดียวต่อเครื่อง:
chezmoi init --apply git@github.com:nisibz/dotfiles.git
# ถ้ามี dotfiles เดิมค้าง: chezmoi จะเจอ conflict — ด้วย chezmoi diff แล้วตัดสินใจ หรือลบออกก่อน apply
```

---

## Tests / validation สรุป

1. `bash -n` ทุก script + `chezmoi doctor`
2. `chezmoi diff` ว่างหลัง apply บนเครื่องนี้
3. ยิง zsh/nvim/starship จริงหลัง apply
4. Dry-run/container test branch arch + ubuntu ของ install script
5. `chezmoi managed` ไม่รวม secrets/`node_modules`/non-target files

## Risks / tradeoffs

- **Workflow เปลี่ยน:** แก้ไฟล์ต้องผ่าน source dir + `chezmoi apply` (เคยชินกับ symlink ที่แก้ที่ไหนก็ได้) — ลดแรงเสียดทานด้วย alias `cz='chezmoi'` เพิ่มใน zshrc ได้
- **repo = source dir:** ต้องจำไว้ว่า structure ชื่อ `dot_*` น่าเกลียดนิดหน่อยแต่ได้ UX `init --apply` จาก GitHub ตรง ๆ
- **`.agents` 447 ไฟล์:** chezmoi จัดการได้ แต่ apply ช้าขึ้นเล็กน้อย — ถ้ารำคาญ แยกไป repo อื่น+submodule ได้ภายหลัง (YAGNI ตอนนี้)
- **Drift opencode/ghostty:** ถ้าเลือกผิดเวอร์ชัน ข้อมูลเก่าหาย — มี backup ใน git history อยู่แล้ว
- **sudo ใน run_once:** บนเครื่องใหม่ fresh install จะถามรหัส — ถือว่าโอเคสำหรับ onboarding script

## Open questions (ถาม user ก่อน Task 4/5)

1. opencode: เก็บเวอร์ชัน repo (มี AGENTS.md/observer/image-hook) หรือเวอร์ชัน live เครื่องนี้ (มี herdr-agent-state)?
2. ghostty: ทำไม live เหลือ `config.ghostty` — ปิด config ไว้ตั้งใจหรือไม่? จะเก็บ `config`+`themes` จาก repo ไว้ไหม?
3. ลบ branch เก่า `chezmoi-setup` หลัง merge ไหม?
4. mac ต้องการ cask ghostty (และอื่น ๆ) ใน Brewfile ไหม?
