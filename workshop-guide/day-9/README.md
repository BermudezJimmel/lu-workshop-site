# Day 9 Hands-on: Pull Requests and Deployment

[Back to the guide index](../README.md)

Lost on a GitHub screen? Open [GitHub Actions step by step](github-actions.md). For pull request screens, see the [Day 8 screen guide](../day-8/github-ui.md).

Simple rule for today: **nobody types on the servers to deploy. A merge deploys.** You use only GitHub and your browser. You get **no AWS access** and **no server access**. The trainer shows every AWS and server step on the shared screen. You only watch those steps.

## Before you start

- Windows: use **Git Bash**. Mac and Linux: use **Terminal**.
- Never type `<` or `>` in a command. The shell reads `<` as a redirect. Set your name once in each terminal window (lower case GitHub username). New window? Run the line again.

```bash
U="your-github-username"
```

  Commands below use `"$U"`.
- Branch name rule: `feature/<username>-<task>`. Folder rule: `participants/<username>/`.
- Work in pairs: **A** and **B**. The trainer assigns the pairs.
- This repo is public. Never paste a secret or an AWS account number in a PR, a comment or the chat.
- Labs 4 and 5 are led by the trainer. You watch and check in your browser.

If you fall behind, ask the trainer which step to skip. Times are estimates. They were not measured with a real class.

## Schedule

| Time | Lab | Who |
|---|---|---|
| 00:00 to 01:00 | Slides and demo | Trainer |
| 01:00 to 01:10 | Lab 0: Get ready | Everyone |
| 01:10 to 01:35 | Lab 1: Pull request and review | Pairs |
| 01:35 to 02:00 | Lab 2: Merge conflict | Pairs |
| 02:00 to 02:02 | Pause | Everyone |
| 02:02 to 02:17 | Lab 3: Watch the staging deploy | Pairs, trainer shares the screen |
| 02:17 to 02:42 | Lab 4: Promote to production | Trainer drives |
| 02:42 to 02:55 | Lab 5: Rollback (one option) | Trainer drives |
| 02:55 to 03:00 | Worksheet and questions | Everyone |

## Run the whole flow (9 steps)

This is the map. Each lab below has the detail. Kitchen words: the push is the **order slip**, staging is the **taste-test kitchen**, the production approval is the **head chef sign-off**, `release.txt` is the **label on the box**.

| # | Step | What you do |
|---|---|---|
| 1 | Make a branch off `staging` | `U="your-github-username"`, `git switch staging`, `git pull --no-rebase`, `git switch -c "feature/$U-hello"`. Edit only your own file in `participants/<username>/`. Commit and push. |
| 2 | Open a PR into `staging` | Base must be `staging`. Compare is your branch. Click **Create pull request** (twice). |
| 3 | The `check` run starts by itself | On the PR page, wait for the green tick. Nobody approves this. |
| 4 | A buddy approves the PR | **Files changed** > **Review changes** > **Approve** > **Submit review**. This is **gate 1**. It protects the code. |
| 5 | Merge into `staging` | **Merge pull request** > **Confirm merge**. Use the plain Merge commit button only. The merge is the order slip: the deploy starts. |
| 6 | Check the taste-test kitchen (staging) | Open `http://lu-staging.workshop.test` and `http://lu-staging.workshop.test/release.txt`. Hard refresh (Cmd+Shift+R or Ctrl+F5). The commit id (the label on the box) must be new. |
| 7 | Open a PR from `staging` into `main` | The trainer does this. Approve it the same way as step 4. |
| 8 | Approve the production deploy | This is **not** on the PR page. Go to the **Actions** tab. Open the newest run. Find the yellow waiting box. Click **Review deployments**, tick `production`, click **Approve and deploy**. This is **gate 2**, the head chef sign-off. Only the trainer can do it. |
| 9 | Check production | Open `http://lu-prod.workshop.test` and `http://lu-prod.workshop.test/release.txt`. Both sites now show the same commit id. |

On a `main` run, `deploy-staging` shows a grey **Skipped** slash. This is correct. It is not an error.

### The two approvals

| | Gate 1: PR review | Gate 2: deployment approval |
|---|---|---|
| Where | On the PR page | **Actions** tab, **Review deployments** |
| Who | A buddy (or the trainer) | Trainer only |
| What it protects | The code | The production server |

More in [Why two gates on production](#why-two-gates-on-production).

---

## What we build today

```text
PR -> merge -> GitHub Actions -> S3 artifact -> SSM Run Command -> Apache on EC2
```

| Piece | Plain meaning |
|---|---|
| `main` | Production. Real users see this. |
| `staging` | Test place. Pull requests land here first. |
| `feature/<username>-<task>` | Your own branch for your change. |
| Names in AWS | You have no AWS resources. Shared things use `lu-<env>` or `lu-<role>`, for example `lu-staging` and `lu-prod`. |
| GitHub Actions | A robot in GitHub. It runs when something is merged. |
| OIDC | The robot proves who it is with a short-lived token. No AWS password is stored in GitHub. |
| S3 bucket | A private box. The robot puts a zip of the site in it. |
| SSM Run Command | AWS sends one command to the server: "deploy this zip". |
| Staging and production servers | Two servers running Apache. **Only the trainer opens them.** |
| Release folder | Each deploy is a new folder. A link called `current` points to the live one. Rollback means pointing the link back. |

Your page is `participants/<username>/index.html`. Only you edit your page. **Never edit the root `index.html`.**

## Check before class

| # | What | Check |
|---|---|---|
| 1 | GitHub account, invite accepted | You can open https://github.com/BermudezJimmel/lu-workshop-site |
| 2 | Git installed | `git --version` |
| 3 | Day 8 access works | SSH: `ssh -T git@github.com` says `Hi <username>!`. HTTPS: `git ls-remote` lists `refs/heads/main` |
| 4 | Git name and email are set | `git config user.name` and `git config user.email` |
| 5 | You know your pair partner | The trainer assigns |
| 5a | Pull works | `git config --global pull.rebase false` (safe to run again). `git config pull.rebase` prints `false` |
| 5b | Hosts lines added (Lab 0, step 2). Do this **before class**. It needs admin rights on your laptop | No admin rights? Tell the trainer before class. You will watch the trainer's screen for Labs 3 to 5 |
| 6 | You need no AWS account | Nothing to check |

Quick checks:

```bash
git --version
git config user.name
git config user.email
```

If the servers are not ready, do Labs 1 and 2 (GitHub only). For Labs 3 to 5, watch the trainer's screen and fill in the worksheet. This is normal.

## Lab 0: Get ready (10 min, everyone)

A and B each do these steps on their own computer.

1. Clone the repo. Use the **same way you used on Day 8**.

SSH:

```bash
git clone git@github.com:BermudezJimmel/lu-workshop-site.git
```

HTTPS:

```bash
git clone https://github.com/BermudezJimmel/lu-workshop-site.git
```

If you already have the folder from Day 8, skip the clone. Run the next commands inside that folder.

Then update `staging`:

```bash
cd ~/lu-workshop/lu-workshop-site
git config --global pull.rebase false
git switch staging
git pull origin staging
ls
```

Expected: you see `index.html`, `assets`, `participants`, `README.md`.

`No such file or directory`? You cloned in another place. Clone again (step 1), then run the `cd` line.

2. Add the hosts line the trainer shows in chat. Do this before class if you can. It is ONE line: one IP, then both names. It looks like this:

```text
47.130.165.1    lu-staging.workshop.test lu-prod.workshop.test
```

Or, one name per line:

```text
47.130.165.1  lu-staging.workshop.test
47.130.165.1  lu-prod.workshop.test
```

If the trainer sends a new IP in chat, change the IP in your hosts line.

**Windows** (needs admin rights):

1. Click Start. Type `Notepad`. **Right-click** Notepad, then **Run as administrator**, then **Yes**.
2. In Notepad click **File**, then **Open**. Type `C:\Windows\System32\drivers\etc\hosts` in the file name box. No file shows? Change the file type box from "Text Documents" to **All Files**.
3. Go to the end of the file. Paste the one line. Click **File**, then **Save**.
4. Cannot save, or no admin rights? Stop. Tell the trainer. You watch the trainer's screen for Labs 3 to 5.

**Mac (quick way):** paste this one line in Terminal. It asks for your laptop password. Run it once only. It adds the line at the end of the file.

```bash
sudo sh -c 'printf "47.130.165.1    lu-staging.workshop.test lu-prod.workshop.test\n" >> /etc/hosts'
```

**Mac and Linux (by hand):** run `sudo nano /etc/hosts`. Paste the one line at the end. Press Ctrl+O, Enter, Ctrl+X. It asks for your laptop password.

The browser says **Not secure**. That is normal today, because the pages use `http`. Old page? Press Ctrl+F5 (Mac: Cmd+Shift+R). On Windows you can also run `ipconfig /flushdns` in Command Prompt.

3. Open `http://lu-staging.workshop.test/` in the browser. Expected: the "LU Workshop Site" page.
4. Open `http://lu-staging.workshop.test/release.txt`. Expected: a long commit id. This tells you which version is live.

**Checkpoint 0:** type "ready" in chat when steps 1 to 4 work.

## Lab 1: Pull request and review (25 min, pairs)

Screen guide: [Day 8 screen guide, Parts 4 and 5](../day-8/github-ui.md).

**A = author, B = reviewer.** Swap if you have time.

Commit message rule: `type: short sentence`. Types: `feat`, `fix`, `docs`, `chore`. One topic per PR. Under 72 characters.

### 1.1 A: make your page on a feature branch

Set your name first (your `U` line from "Before you start"). The page gets your name by itself. You do not edit anything inside the next box. If your page already exists from Day 8, this replaces it. That is fine. Missed Day 8? Start here. This step makes your folder.

```bash
[ -n "$U" ] || echo "STOP. U is empty. Run the U= line first, then paste this block again."
git switch staging
git pull origin staging
git switch -c "feature/${U:?}-day9"
mkdir -p "participants/${U:?}"
cat > "participants/${U:?}/index.html" <<EOF
<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>Hello</title></head>
<body>
  <h1>Hello from $U</h1>
  <p>My favorite AWS service: CHANGE-ME</p>
</body>
</html>
EOF
git add "participants/$U/index.html"
git commit -m "feat: add my participant page"
git push -u origin "feature/$U-day9"
```

The branch is `feature/<username>-day9`. It does not clash with your Day 8 branch `feature/<username>-hello`.

Expected (last lines): `* [new branch] feature/<username>-day9 -> feature/<username>-day9` (with your name)

### 1.2 A: open the PR into `staging`

1. In GitHub, click **Pull requests**, then **New pull request**.
2. **base: staging**, **compare: feature/<username>-day9**. The base must be `staging`, not `main`.
3. Title:

```text
feat: add my participant page
```

4. Description: what, why, how to test (one line each).
5. Click **Create pull request**. Send the PR link to B.

### 1.3 B: review

1. Open the PR. Click **Files changed**.
2. Move the mouse over a line number. Click the blue **+**. Write an inline comment, for example:

```text
Please name your favorite AWS service. Not CHANGE-ME.
```

3. Click **Start a review**.
4. Click **Review changes** (top right), then **Request changes**. Write a summary. Click **Submit review**.

### 1.4 A: fix and push

Open your `participants/<your-username>/index.html` in VS Code. Replace `CHANGE-ME` with a real answer. Save. Then:

```bash
git add "participants/$U/index.html"
git commit -m "fix: name my favorite service"
git push
```

The new commit shows up in the PR. Reply to B's comment. Click **Resolve conversation**.

### 1.5 B: approve and merge

1. **Files changed**, then **Review changes**, then **Approve**, then **Submit review**.
2. **Conversation** tab, then **Merge pull request**, then **Confirm merge**. Use the plain **Merge commit** button, not Squash or Rebase.

Expected: a purple **Merged** badge. Open the **Actions** tab. A run named `deploy` starts for `staging`. Lab 3 follows this run.

You also see a small check named **check** on your PR. Green means no symlink, no file over 5 MB, folder name OK. A red X means: reviewer, do not approve yet.

The direct-push test is Day 8 Lab 6B. We do not repeat it today.

**Checkpoint 1:** paste a screenshot of your **Merged** PR in chat. It shows B's inline comment and the approval.

## Lab 2: Merge conflict (25 min, pairs)

Goal: A and B change the **same line** of **A's page** from two branches. B's PR conflicts. B fixes it.

Set two variables. `U` is **your** username. `A` is the username of **A**. A and B both use A's page. For A, the two are the same.

```bash
U="your-github-username"
A="a-github-username"
```

**Both** update `staging`:

```bash
[ -n "$U" ] && [ -n "$A" ] || echo "STOP. U or A is empty. Run the U= and A= lines first, then paste this block again."
git switch staging
git pull origin staging
```

**A:**

```bash
git switch -c "feature/${U:?}-title"
sed -i.bak 's#<h1>.*</h1>#<h1>Title by A</h1>#' "participants/$A/index.html" && rm "participants/$A/index.html.bak"
git add "participants/$A/index.html"
git commit -m "docs: title by A"
git push -u origin "feature/$U-title"
```

Open a PR into **staging**.

**B:** do this before A merges. The file path uses **A's** username (`$A`). The branch name uses your own (`$U`).

```bash
git switch -c "feature/${U:?}-title"
sed -i.bak 's#<h1>.*</h1>#<h1>Title by B</h1>#' "participants/$A/index.html" && rm "participants/$A/index.html.bak"
git add "participants/$A/index.html"
git commit -m "docs: title by B"
git push -u origin "feature/$U-title"
```

Open a PR into **staging**.

If `sed -i.bak` fails, edit the `<h1>` line by hand.

**A and B together:** B reviews A's PR. A's PR is **merged first**. Now B's PR says **"This branch has conflicts that must be resolved"**.

**B: fix it on your computer**

```bash
git switch "feature/$U-title"
git fetch origin
git merge --no-edit origin/staging
```

`--no-edit` keeps Git from opening a text editor. Stuck in the editor (vim)? Press Esc, type `:wq`, press Enter.

Expected:

```text
CONFLICT (content): Merge conflict in participants/<A-username>/index.html
Automatic merge failed; fix conflicts and then commit the result.
```

Open the file. You see this:

```text
<<<<<<< HEAD
  <h1>Title by B</h1>
=======
  <h1>Title by A</h1>
>>>>>>> origin/staging
```

1. Decide the final text with A. Example: `<h1>Title by A and B</h1>`.
2. Fix the file. Two ways:
   - By hand: delete the three marker lines. Keep only the final line.
   - In VS Code: buttons show above the conflict. **Accept Current Change** keeps your text (B). **Accept Incoming Change** keeps A's text. **Accept Both Changes** keeps both. Pick one, then edit the line to the final text.
3. Finish:

```bash
git diff --check
git add "participants/$A/index.html"
git commit -m "docs: merge titles from A and B"
git push
```

`git diff --check` prints nothing if no marker is left.

The PR turns green. A approves. B merges.

**Checkpoint 2:** the PR shows **Merged** and the conflict banner is gone. Paste a screenshot in chat.

## Lab 3: Watch the staging deploy (15 min)

Screen guide: [Parts 3 and 7](github-actions.md).

Every merge into `staging` starts the workflow. You merged at least 2 PRs, so you have 2 or more runs.

### 3.1 Watch the run

1. In GitHub open **Actions**, then the workflow **deploy**. Click the newest run on branch `staging`.
2. Open the job **deploy-staging**. Read the steps in order and say what each does:

| Step | What it does |
|---|---|
| Job `deploy-staging` | Runs only for the `staging` branch. `main` has its own job `deploy-prod`. |
| Build zip | Checks the files. Packs the site into `site.zip`. Writes `release.txt` (the commit id). |
| Configure AWS credentials | Gets a short-lived AWS token with OIDC. No stored key. |
| Upload and deploy | Puts the zip in a private S3 bucket. Then sends the deploy command to the staging server. |

3. In the last step, find the line that starts with `DEPLOYED staging/`.
4. This log is public. If you ever see an AWS account number in it, tell the trainer.

Expected: all steps green. If your run says **Canceled**, that is normal. Another merge came right after yours. The newer run includes your change too.

### 3.2 Check in the browser

Open these three pages:

```text
http://lu-staging.workshop.test/participants/<your-username>/
http://lu-staging.workshop.test/release.txt
http://lu-staging.workshop.test/
```

Type your own username in the first line. Do not type the `<` and `>`.

Expected: your page, a commit id, and the home page with the label `staging` and your user name (your folder name) in the list. Press **Ctrl+F5** (Mac: **Cmd+Shift+R**) if you see the old page.

Compare `release.txt` with the commit id on the run page. The first 7 characters should match.

### 3.3 Watch the trainer open the server (watch only)

The trainer shares the screen and opens the staging server. The trainer lists the release folders and shows which one `current` points to. You do not log in to the server. You do not need an AWS account.

**Checkpoint 3:** paste in chat the name of the release folder that `current` points to (read it from the trainer's screen), and the first 7 characters of `release.txt`.

## Lab 4: Promote to production (25 min, trainer drives)

Screen guide: [Parts 5 and 6](github-actions.md).

Production changes only by a PR from `staging` into `main`, approved by someone who did not write it.

**Trainer**
1. Opens one PR: base `main`, compare `staging`, title `release: day 9 class`.
2. Asks two volunteer pairs to review.

**Volunteer pairs (review the PR)**
1. Open **Files changed**. Find your page. Check that nothing outside `participants/<username>/` was changed. Reject any change to `.github/`, `assets/` or the root `index.html`.
2. Leave one inline comment. Example:

```text
Looks good, only page files.
```

3. Click **Review changes**, then **Approve**.

**Everyone else (read only)**
1. Open the PR. Find your page in **Files changed**. Reply in the PR conversation with a check mark emoji.
2. Open the **Actions** tab and wait.

**Trainer** merges the PR. A `deploy` run starts on `main`. The job `deploy-prod` waits with the message "Waiting for review". The trainer approves the deploy. This is the second gate.

**Everyone: check production**

```text
http://lu-prod.workshop.test/participants/<username>/
http://lu-prod.workshop.test/release.txt
```

Expected: your page is on production. `release.txt` shows a new commit id. It is not the same as on staging, because the merge makes a new commit. The content is the same.

**Checkpoint 4:** paste the production URL of your page and the first 7 characters of the production `release.txt`.

### Why two gates on production

| Gate | Who | What it stops |
|---|---|---|
| PR into `main` needs 1 approval | A person who did not write the change | A bad change reaching `main` |
| The `production` deploy needs a click | The trainer | A merge that nobody meant to deploy |

## Lab 5: Rollback (13 min, trainer drives, everyone watches)

Pretend the last production release is bad. We go back. The trainer shows **one** of two ways live and explains the other. You only watch. (Both are on the slide "Rollback: Two Ways".) Both need the trainer's morning test run. Without it, the trainer explains both and does not run them.

- **Option A:** the trainer re-runs an older green deploy from the **Actions** tab. This leaves a record in the Actions history.
- **Option B:** the trainer points the `current` link on the production server back to the previous release folder. This is faster. It leaves no record in Git.

After the rollback, reload this page. It shows the older commit id:

```text
http://lu-prod.workshop.test/release.txt
```

Remember: the next merge to `main` deploys again and replaces the rollback. A rollback is a pause, not a fix. Fix the problem in Git, then promote the fix.

**Checkpoint 5:** write in the worksheet which option is faster, and which one leaves a record in Git. You saw one live. The other is on the slide.

## Worksheet

1. Write the flow in your own words, 6 boxes: PR, merge, GitHub Actions, S3, SSM Run Command, Apache.
2. Why does the pipeline not use an AWS access key?
3. Why can the staging deploy not change production?
4. Why do the servers need no GitHub key and no git?
5. Rollback: name the two ways and one risk of each.
6. List three rules you will use in your own team. Example: no direct push, one topic per PR, review by a second person.

## Troubleshooting

| # | Symptom | What to do |
|---|---|---|
| 1 | `git push` says `Permission denied (publickey)` | This is a Day 8 SSH key problem. Ask for help in chat. |
| 2 | `git push` is rejected on `feature/...` with "fetch first" | Run the command below the table, then push again. |
| 3 | PR base is `main` by mistake | On the PR page click **Edit** (top right). Change the base to `staging`. |
| 4 | `fatal: A branch named ... already exists` | You did that step before. Use `git switch <branch>`. |
| 5 | `Everything up-to-date` on a push | You have no new commit. Make a commit first. |
| 5a | `No such file or directory: username` or `syntax error near unexpected token` | You typed `<` or `>` in a command. Set `U="your-github-username"` and use `"$U"`. |
| 6 | Merge button is grey | You need 1 approval from another person, or the branch has conflicts. |
| 7 | Run is red at "Configure AWS credentials" | Tell the trainer. Do not retry 10 times. |
| 8 | Page does not open | Check your hosts file (Lab 0, step 2). `ping lu-staging.workshop.test` must show the IP the trainer put in chat. Try a private window. Windows: run `ipconfig /flushdns`. |
| 9 | Page is the old one | Press Ctrl+F5 (Mac: Cmd+Shift+R). Check `release.txt`. |
| 10 | Run is red at "Upload and deploy" | Tell the trainer. The old site stays up. |
| 11 | Where do I log in to the server? | You do not. The trainer does it on the shared screen. |
| 12 | Run says "Canceled" | Normal when many people merge together. |
| 13 | The **check** on your PR is red | Read the line that starts with `FAIL:`. Fix it and push again. |
| 14 | The production run says "Waiting for review" | Normal. The trainer must click Approve. |

For problem 2:

```bash
git pull --no-rebase origin "feature/$U-day9"
```

## Official documentation

- Re-running workflows and jobs: https://docs.github.com/en/actions/managing-workflow-runs-and-deployments/managing-workflow-runs/re-running-workflows-and-jobs
- About protected branches: https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches
- About pull request reviews: https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/reviewing-changes-in-pull-requests/about-pull-request-reviews
- Managing environments for deployment: https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments
