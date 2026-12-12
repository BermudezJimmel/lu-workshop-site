# Day 8 Hands-on: Git and GitHub with one shared repo

[Back to the guide index](../README.md)

Repo for the class: https://github.com/BermudezJimmel/lu-workshop-site (public)

Today you learn Git and GitHub. Today there is **no deploy** and **no AWS**. You only use Git, GitHub and your browser.

## Before you start

- Windows: use **Git Bash** for every command. Mac and Linux: use **Terminal**.
- Replace `<username>` with your **GitHub username**. Do not type the `<` and `>`.
- The repo owner is always `BermudezJimmel`.
- Branch name rule: `feature/<username>-<task>`. Folder rule: `participants/<username>/`.
- "Expected" shows what you should see. Your output can differ a little.

## Pre-work (do this before class)

1. Make a free GitHub account: https://github.com/signup. Turn on 2-step login. Send your username to the trainer.
2. Open the email "invitation to collaborate on lu-workshop-site" and click **Accept**. Do it at least 1 day before class.
3. Install **Git**: https://git-scm.com/downloads. On Windows, choose the default options. This also gives you Git Bash.
4. Install **VS Code**: https://code.visualstudio.com/
5. In GitHub go to Settings, then Emails. Tick **Keep my email addresses private**. Write down your noreply address. It looks like `12345678+yourname@users.noreply.github.com`.
6. Tell the trainer who your **buddy** is. You review each other's work.

Check Git:

```bash
git --version
```

## Lab 0: Check your tools and Git identity

Goal: Git works and your commits use your private (noreply) email.

1. Check Git.

```bash
git --version
```

Expected: `git version 2.x.x`.

2. Set your name and your **noreply** email. Use the address from GitHub Settings, Emails. Do not use your school or personal email. Commits show the email to everyone.

```bash
git config --global user.name "Your Name"
git config --global user.email "12345678+yourname@users.noreply.github.com"
```

3. Check.

```bash
git config --global --list
```

Expected: you see `user.name` and `user.email` with `users.noreply.github.com`.

**Checkpoint 0:** this command prints a `users.noreply.github.com` address.

```bash
git config --global user.email
```

## Lab 1: SSH key (or HTTPS login)

Goal: your computer can talk to GitHub without a password each time.

You make a **key pair**. The **private** key stays on your computer. The **public** key goes to GitHub. Never share the private key (the file without `.pub`).

### Option A: SSH (recommended)

1. Look for existing keys.

```bash
ls -al ~/.ssh
```

If you see `id_ed25519` and `id_ed25519.pub`, you already have a key. Skip to step 3.

2. Make a new key. Press **Enter** for the file name. Type a passphrase and remember it. Use your own noreply email in the command.

```bash
ssh-keygen -t ed25519 -C "12345678+yourname@users.noreply.github.com"
```

3. Start the agent and add the key.

```bash
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
```

Expected: `Identity added: ...`

4. Copy the **public** key. Pick the command for your system.

macOS:

```bash
pbcopy < ~/.ssh/id_ed25519.pub
```

Windows (Git Bash):

```bash
clip < ~/.ssh/id_ed25519.pub
```

Linux (then select and copy the text):

```bash
cat ~/.ssh/id_ed25519.pub
```

5. In GitHub: click your picture (top right), then **Settings**, then **SSH and GPG keys**, then **New SSH key**. Title: `LU workshop laptop`. Key type: **Authentication Key**. Paste the key. Click **Add SSH key**.

6. Test.

```bash
ssh -T git@github.com
```

The first time, Git asks `Are you sure you want to continue connecting (yes/no)?`. Check the fingerprint against the official list: https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints . If it matches, type `yes`.

Expected:

```text
Hi <username>! You've successfully authenticated, but GitHub does not provide shell access.
```

### Option B: HTTPS login (use this if SSH is stuck after 5 minutes)

Use the HTTPS clone link in Lab 2. Git opens a browser window to sign in. Do not type your GitHub password in the terminal. More help: https://docs.github.com/en/get-started/git-basics/caching-your-github-credentials-in-git

**Checkpoint 1:** Option A says `Hi <username>!`. For Option B, this command lists `refs/heads/main`:

```bash
git ls-remote https://github.com/BermudezJimmel/lu-workshop-site.git
```

## Lab 2: Clone the shared repo

Goal: a copy of `lu-workshop-site` on your computer.

1. Make a work folder.

```bash
mkdir -p ~/lu-workshop && cd ~/lu-workshop
```

2. Clone. Use **one** of the two commands.

Option A (SSH):

```bash
git clone git@github.com:BermudezJimmel/lu-workshop-site.git
```

Option B (HTTPS):

```bash
git clone https://github.com/BermudezJimmel/lu-workshop-site.git
```

3. Go into the folder.

```bash
cd lu-workshop-site
```

4. Look around.

```bash
ls
git status
git branch -a
git log --oneline -5
```

Expected: `On branch main` and `nothing to commit, working tree clean`.

5. Open the folder in VS Code.

```bash
code .
```

6. Switch to `staging`. This is the shared test branch.

```bash
git switch staging
git pull
```

**Checkpoint 2:** `git branch` shows `* staging`.

## Break (10 minutes)

## Lab 3: Branch, edit, commit

Goal: your own branch with one commit.

Rule: **one participant, one folder**. You copy `participants/_template/` to `participants/<username>/` and change only that folder. **Never edit the root `index.html`.**

1. Be on `staging` and up to date.

```bash
git switch staging
git pull
```

2. Make your branch. Example: `feature/alice-hello`.

```bash
git switch -c feature/<username>-hello
```

3. Copy the template to your own folder. Put your GitHub username in the first line.

```bash
U="your-github-username"
cp -r participants/_template "participants/$U"
```

Check that the file is there:

```bash
ls "participants/$U"
```

Expected: you see `index.html`.

4. Open `participants/<username>/index.html` in VS Code. Replace `GITHUB-USERNAME` (two places) with your first name. Replace `CHANGE-ME` with one harmless sentence about yourself. Save the file. The repo is public: no phone numbers, no passwords, no private data.

5. See what changed.

```bash
git status
```

Expected: `Untracked files:` and `participants/<username>/`.

6. **`.gitignore` check.** Make two files that must never go to Git.

```bash
echo "SECRET_KEY=not-a-real-secret" > .env
touch .DS_Store
git status
```

Expected: `.env` and `.DS_Store` are **not** listed. Ask Git why:

```bash
git check-ignore -v .env .DS_Store
```

Remove the test files:

```bash
rm .env .DS_Store
```

7. Stage only your folder, then save the commit. Do **not** use `git add .` today.

```bash
git add participants/<username>/
git status
git commit -m "Add <username> page"
```

8. See your history.

```bash
git log --oneline -3
```

Commit message rules: short first line (under 60 characters), start with a verb, one idea per commit.

**Checkpoint 3:** your message is on top of `git log --oneline -1`. `git status` says `nothing to commit, working tree clean`. `.env` was never listed.

## Lab 4: Push and open your first pull request

Goal: your branch is on GitHub and a pull request (PR) asks to merge it into `staging`.

1. Push your branch.

```bash
git push -u origin feature/<username>-hello
```

2. In the browser open https://github.com/BermudezJimmel/lu-workshop-site . A yellow banner shows **Compare & pull request**. Click it. No banner? Click **Pull requests**, then **New pull request**.

3. **Check the two boxes at the top.** This is the most common mistake.
   - **base:** `staging` (the default is `main`, change it)
   - **compare:** `feature/<username>-hello`

4. Title: `Add <username> page`. Write 2 lines: what you changed and which file. Open the **Files changed** tab. Only `participants/<username>/...` should be there. If you see other files, stop and ask.

5. Click **Create pull request**.

6. Write your PR link in the class chat.

A small check named `check` may start on your PR. Green is fine. If it is red, read the message and tell the trainer.

If `git push` says `403` or `Permission denied`, you did not accept the invite. See Troubleshooting 1.

If you opened the PR into `main` by mistake: click **Edit** next to the title and change the base branch to `staging`. Do not merge it.

**Checkpoint 4:** the PR shows base `staging`, one commit, one changed folder.

## Lab 5: Review your buddy's PR and merge into `staging`

Goal: someone else reads your change before it is merged.

1. Open your **buddy's** PR from the class chat. Click **Files changed**.
2. Check: only their own folder changed. No secrets. Hover over a line and click the blue `+` to write one comment.
3. Click **Review changes**. Write one sentence. Choose **Approve**. Click **Submit review**. You cannot approve your own PR.
4. Wait for your buddy to approve **your** PR.
5. Merge **your own** PR: **Merge pull request**, then **Confirm merge**. Then click **Delete branch**.
6. Update your computer.

```bash
git switch staging
git pull
git fetch --prune
git branch -d feature/<username>-hello
```

If `git branch -d` says `not fully merged`, your PR is not merged yet. Do not use `-D`.

7. Look at the merged work.

```bash
git log --oneline -5
```

**Checkpoint 5:** `ls participants/` on `staging` shows more than your folder. Your PR page says **Merged**.

Conflicts: everybody edits only their own folder, so you should not get conflicts today. Day 9 makes one on purpose.

## Lab 6: Branch protection

Goal: see that `main` and `staging` cannot be changed by a direct push.

### 6A. The trainer shows the rules (watch only)

The trainer creates protection rules on `main` and `staging` on the shared screen. You only watch. You do not change any setting.

The rules are: a pull request is required, 1 approval is needed, and nobody can bypass the rules. Force push and delete are off.

### 6B. Hands-on: try a direct push

Use `README.md` only. Never `index.html`. You need a **new commit**. If you push with no new commit, Git says `Everything up-to-date` and nothing is rejected.

1. Go to `main` and make a test commit.

```bash
git switch main
git pull
echo "<!-- direct push test by <username> -->" >> README.md
git add README.md
git commit -m "Test: direct push to main"
```

2. Try to push.

```bash
git push origin main
```

Expected: the push is rejected. You see `GH006: Protected branch update failed` or `protected branch hook declined`. This is good. The rule works.

3. Undo your test commit. This deletes only the test commit on your computer.

```bash
git fetch origin
git reset --hard origin/main
git status
```

Expected: `Your branch is up to date with 'origin/main'` and `nothing to commit, working tree clean`.

If the push **worked**, tell the trainer right away. Do not push anything else.

**Checkpoint 6:** you saw the rejection, and `git status` is clean after the reset.

## Wrap-up: outcomes checklist

| # | Outcome | Proof |
|---|---|---|
| 1 | I can clone the shared repo | Checkpoint 2 |
| 2 | I made a branch and a commit | Checkpoint 3 |
| 3 | I pushed and opened a PR into `staging` | Checkpoint 4 |
| 4 | I reviewed a PR and merged it | Checkpoint 5 |
| 5 | I know why `main` is protected | Checkpoint 6 |
| 6 | I know `.env` and keys never go to Git | Lab 3, step 6 |

Day 9 uses this same repo. Keep your local clone. Do not delete the repo. Do not delete your SSH key.

Homework (optional): make another branch and add a second page in your folder. Open a PR into `staging`.

```bash
git switch staging
git pull
git switch -c feature/<username>-about
```

## Secrets and Git (read only)

- A secret is a password, an API key, a private key (`id_ed25519`), or a `.env` file.
- **Never commit a secret.** This repo is public. Git keeps history. Deleting the file in a new commit does not remove it from old commits.
- If a secret was committed: treat it as stolen, change it at the source, and tell the trainer.
- Use `.gitignore` to keep local secret files out.
- Before every commit, check what you are about to save:

```bash
git status
git diff --staged
```

## Troubleshooting

| # | Problem | Fix |
|---|---|---|
| 1 | `403` or `Permission denied` on **push** | You have not accepted the invite, or the username was wrong. Open the invite email, or look at https://github.com/notifications . Tell the trainer your exact username. |
| 2 | Git asks for the passphrase on every push (Windows) | Use Option B (HTTPS), or ask the trainer. |
| 3 | `Permission denied (publickey)` | The key is not added to GitHub, or the agent does not hold it. Run the two commands below the table. Check that you pasted the `.pub` file. |
| 4 | `Bad configuration option: usekeychain` (macOS) | Ask the trainer. |
| 5 | `Please tell me who you are` when committing | Do Lab 0, step 2. |
| 6 | The direct push to `main` was accepted | Tell the trainer right away. |
| 7 | `Everything up-to-date` in Lab 6 | You had no new commit. Make the test commit first. |
| 8 | `! [rejected] ... (fetch first)` | Run `git pull`, then push again. Never use `--force`. |
| 9 | The PR shows many files you did not change | You branched from an old `staging`, or used `git add .`. Ask the trainer. Do not merge. |
| 10 | The PR base is `main` | Edit the PR. Change the base to `staging`. |
| 11 | `Your local changes would be overwritten by checkout` | You have unsaved changes. Commit them first. Ask the trainer. |
| 12 | `git branch -d` says not fully merged | The PR is not merged yet. Merge it first. Do not use `-D`. |
| 13 | I committed `.env` or a key by mistake | Stop. Do not push. Tell the trainer. If you did not push yet, run the command below the table. |

For problem 3:

```bash
ssh-add -l
ssh-add ~/.ssh/id_ed25519
```

For problem 13 (undo the last commit, keep your files):

```bash
git reset --soft HEAD~1
```

## Official documentation

- Protected branches: https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches
- New SSH key: https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent
- Add the key to GitHub: https://docs.github.com/en/authentication/connecting-to-github-with-ssh/adding-a-new-ssh-key-to-your-github-account
- Test your SSH connection: https://docs.github.com/en/authentication/connecting-to-github-with-ssh/testing-your-ssh-connection
- Commit email address: https://docs.github.com/en/account-and-profile/how-tos/email-preferences/setting-your-commit-email-address
