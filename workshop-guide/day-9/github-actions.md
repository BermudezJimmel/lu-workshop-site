# Day 9: GitHub Actions step by step

This guide shows what a **workflow** is, how to read ours, and where to click on github.com to watch it run. Use it next to the main [Day 9 guide](README.md).

You do **not** need AWS access. You only need GitHub and a browser. The trainer does every AWS and server step on the shared screen.

A line that starts with `> Screenshot:` is a picture the trainer adds to the class slides.

| Part | What | Used in |
|---|---|---|
| 0 | The kitchen story and the whole flow in one picture | Talk |
| 1 | What a workflow is | Talk |
| 2 | Read the workflow files, line by line | Talk and Lab 3 |
| 3 | The Actions tab: read a run | Lab 3 |
| 4 | Secrets and variables | Talk |
| 5 | Environments | Talk and Lab 4 |
| 6 | Approve a production deploy | Lab 4 |
| 7 | How to know what was deployed | Lab 3 and Lab 4 |

Docs were read on 2026-12-13. The links are at the end.


## The kitchen story (one picture for the whole day)

CI/CD can sound hard. So we use **one story**: a restaurant kitchen. CI means every change is **tasted and checked** by a robot. CD means the dish is **delivered the same way every time**.

| CI/CD idea | In the kitchen | Where the picture stops being true |
|---|---|---|
| Workflow file (`.yml`) | The recipe card | A person can guess when a recipe is unclear. A machine runs the file exactly as written. One wrong space can stop it. |
| `on:` (the trigger) | An order slip arrives | A slip is written by a person. Events also come from a push, a pull request, a timer or a button. |
| Runner | A cook station, cleaned after each order | A runner is a fresh virtual machine. It is deleted after the job. Nothing stays on it. |
| Job | One dish | Jobs can run at the same time or wait for each other. |
| Step | One cooking step | Steps run in order on the same station. If one fails, the next ones do not run. |
| `uses:` | A ready-made sauce from the shelf | Someone else made the sauce. We pin one exact version (the long code after `@`) so it cannot change under us. |
| `run:` | The cook does it by hand | Same as typing a command in your terminal. |
| `permissions:` | Which cupboards the cook may open | `contents: read` = may read the recipe book. `id-token: write` = may ask for a visitor pass. |
| Pull request | A new recipe idea handed to a colleague to taste | A PR also keeps a written record and allows a comment on one line. |
| Branch protection | Nobody edits the master recipe book directly | GitHub enforces the rule. It does not rely on trust. |
| Artifact (the zip in S3) | The packed food box | The box is one zip in a private bucket. The server takes this same box. It is not cooked again. |
| Staging (`lu-staging`) | The taste-test kitchen | Staging is a real server on AWS, built like production. |
| Production (`lu-prod`) | Serving the customer | Real users see it. A mistake is public. |
| Required reviewer | The head chef signs off | The reviewer clicks a button on GitHub. The click is recorded with the person's name. |
| OIDC | A one-time visitor pass, not a permanent key | GitHub makes the pass and AWS checks it. It lasts about one hour. It names the exact repo and branch. |
| Secret | A locked recipe drawer | Nobody can read it back, not even the owner. It can only be replaced. The log shows `***`. |
| Variable | The menu board on the wall | Anyone who can open the page can read it. Never write a private thing there. |
| Rollback | Serve yesterday's good batch | Only the files go back. Data in a database would not. We have no database today. |
| `release.txt` | The label on the box | It is a plain file with the commit id. Our build script writes it. |

### The whole flow in one picture

The diagram below shows the full path. GitHub draws it for you.

```mermaid
flowchart LR
  A["Your laptop<br/>write a new recipe"] --> B["Feature branch<br/>your own test pot"]
  B --> C["Pull request<br/>hand the card over"]
  C --> D["Review<br/>a colleague tastes"]
  D --> E["Merge to staging<br/>into the recipe book"]
  E --> F["GitHub Actions<br/>order slip + cook station"]
  F --> G["OIDC login<br/>visitor pass, no key"]
  G --> H["S3 bucket<br/>packed food box"]
  H --> I["SSM command<br/>tell the server"]
  I --> J["lu-staging<br/>taste-test kitchen"]
  J --> K["PR staging to main<br/>ask to serve it"]
  K --> L{"Approval<br/>head chef signs off"}
  L --> M["lu-prod<br/>serve the customer"]
```

> Screenshot: this page on github.com, with the diagram drawn (to check that it renders).

![The guide page with the diagram](../images/d9-69-mermaid-render.png)

---

## Part 1. What a workflow is

**Kitchen picture:** the workflow is the **recipe card**. The robot cook follows it step by step when an order slip (an event) arrives.

A **workflow** is a written list of jobs that GitHub runs for you when something happens in your repo. Example: when someone pushes to `staging`.

The real parts, in kitchen words:

| Kitchen | Real part |
|---|---|
| The recipe card | A YAML file in `.github/workflows/` |
| An order slip arrives | The **event**, set by `on:` |
| One dish | A **job** |
| One cooking step | A **step** |
| The cook station | A **runner**: a fresh machine GitHub starts for you and deletes after |

Our repo has three workflow files in `.github/workflows/`:

| File | Name on the Actions tab | When it runs |
|---|---|---|
| `check.yml` | **check** | On every pull request into `staging` or `main`. No AWS. |
| `deploy.yml` | **deploy** | On every push to `staging` or `main` (that means after a merge). |
| `preflight.yml` | **preflight** | Only when the trainer starts it by hand. |

To see them on GitHub: **Code** tab, open the `.github` folder, open `workflows`, click a file.

> Screenshot: the `.github/workflows` folder on GitHub with the three files.

![The workflows folder](../images/d9-99-workflows-folder.png)

---

## Part 2. Read the workflow files, line by line

The real files are on the `main` branch of https://github.com/BermudezJimmel/lu-workshop-site (open the **Code** tab, then the `.github/workflows` folder). Lines below are copied from them.

You do not need to learn YAML. You need to know what each key word means.

### 2.1 `check.yml`: the small one

**Kitchen picture:** this is the robot taster. It tastes every recipe change before a person reads it. *It stops being true here:* the robot cannot say if the dish is a good idea. A person still reads the change.

```yaml
name: check

on:
  pull_request:
    branches: [staging, main]

permissions:
  contents: read

jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@d23441a48e516b6c34aea4fa41551a30e30af803  # v6.1.0
      - name: Same checks as the deploy build
        run: bash .github/scripts/build.sh staging
```

| Line | What it means |
|---|---|
| `name: check` | The name you see in the Actions tab. |
| `on:` | **When** to run. This starts the list of events. |
| `pull_request:` and `branches: [staging, main]` | Run when a pull request goes into `staging` or `main`. |
| `permissions:` and `contents: read` | What the robot is allowed to do with your repo. Here it can only **read** the files. Least power is safest. |
| `jobs:` | The list of jobs starts here. |
| `check:` | The name of the one job. You choose this name. |
| `runs-on: ubuntu-latest` | The machine to use. A fresh Linux machine from GitHub. |
| `steps:` | The list of steps in this job. They run in order. |
| `- uses: actions/checkout@...` | Use a ready-made step made by someone else. This one copies your repo onto the machine. The long code after `@` pins one exact version. |
| `- name:` | A label for the step. You see it in the log. |
| `run: bash .github/scripts/build.sh staging` | Run a command in the shell. This runs our build script. It checks file names, symlinks and sizes. |

`uses:` means **use a ready-made step**. `run:` means **type this command**.

If this job fails, you see a red cross on your PR. The reviewer should not approve yet.

### 2.2 `deploy.yml`: top of the file

```yaml
name: deploy

on:
  push:
    branches: [staging, main]

concurrency:
  group: deploy-${{ github.ref_name }}
  cancel-in-progress: false

permissions:
  contents: read
```

| Line | What it means |
|---|---|
| `on: push: branches: [staging, main]` | Run after a push to `staging` or `main`. A merged PR makes a push. |
| `concurrency:` | One deploy per branch at a time. A second run waits. |
| `group: deploy-${{ github.ref_name }}` | The group name has the branch name in it. `${{ ... }}` is a value GitHub fills in. |
| `cancel-in-progress: false` | Do not stop a deploy that has already started. |
| `permissions: contents: read` | The default for the whole file: read only. |

### 2.3 `deploy.yml`: the staging job

**Kitchen picture:** one dish (the job) made at a fresh cook station (`runs-on:`). The cook asks for a visitor pass (`id-token: write`), uses a ready-made sauce (`uses:`), and does steps by hand (`run:`). The role name sits in the locked drawer (`secrets.`). *It stops being true here:* the station is deleted after the job, not washed.

```yaml
jobs:
  deploy-staging:
    if: ${{ github.ref_name == 'staging' && vars.DEPLOY_ENABLED == 'true' }}
    runs-on: ubuntu-latest
    permissions:
      id-token: write   # ask GitHub for the OIDC token
      contents: read    # checkout
    env:
      TARGET: staging
      ARTIFACT_BUCKET: ${{ vars.ARTIFACT_BUCKET }}
    steps:
      - uses: actions/checkout@d23441a48e516b6c34aea4fa41551a30e30af803  # v6.1.0
      - name: Build zip (checks symlinks, size, folder names)
        run: bash .github/scripts/build.sh "$TARGET"
      - name: Configure AWS credentials (OIDC, no stored keys)
        uses: aws-actions/configure-aws-credentials@dc15517bef6b1d2dbba9c6871a971c61ecfbc08e  # v6.3.2
        with:
          role-to-assume: ${{ secrets.ROLE_STAGING_ARN }}
          role-session-name: gha-${{ github.run_id }}
          aws-region: ${{ vars.AWS_REGION }}
          mask-aws-account-id: true
      - name: Upload and deploy
        run: bash .github/scripts/ssm-deploy.sh
```

| Line | What it means |
|---|---|
| `deploy-staging:` | The job name. |
| `if: ... github.ref_name == 'staging' ...` | Only run this job on the `staging` branch. On `main`, this job is **Skipped**. |
| `vars.DEPLOY_ENABLED == 'true'` | A switch. The trainer turns it on. If it is off, the whole run shows **Skipped**. |
| `permissions:` in the job | Overrides the default for this job only. |
| `id-token: write` | Lets this job ask GitHub for a short-lived **OIDC token**. This is how GitHub proves to AWS who it is. No password and no key is stored. |
| `contents: read` | Still needed to copy the repo. |
| `env:` | Settings (environment variables) for every step. `${{ vars.NAME }}` reads a repo **variable**. |
| `with:` | The inputs for a `uses:` step. |
| `role-to-assume: ${{ secrets.ROLE_STAGING_ARN }}` | Which AWS role to use. The value comes from a **secret** (Part 4). |
| `mask-aws-account-id: true` | Hide the AWS account number in the log. The log is public. |
| `run: bash .github/scripts/ssm-deploy.sh` | Send the zip to the server. The trainer's AWS side does the rest. |

### 2.4 `deploy.yml`: the production job

**Kitchen picture:** the head chef must sign off before this dish leaves the kitchen (`environment: production`). *It stops being true here:* the chef is a person who clicks a button on GitHub. The click is recorded.

It looks almost the same. These lines are different:

```yaml
  deploy-prod:
    if: ${{ github.ref_name == 'main' && vars.DEPLOY_ENABLED == 'true' }}
    runs-on: ubuntu-latest
    # The run stops here until the reviewer set on the Environment clicks Approve.
    environment: production
```

| Line | What it means |
|---|---|
| `if: ... == 'main'` | This job runs only on the `main` branch. |
| `environment: production` | This job uses the GitHub **Environment** called `production`. The Environment has a rule: a person must approve first. The run **stops and waits** here (Part 5 and Part 6). |
| `role-to-assume: ${{ secrets.ROLE_PROD_ARN }}` | A different role for production. A staging job can never use it. |

### 2.5 `preflight.yml`

`on: workflow_dispatch` means: run only when a person clicks **Run workflow** on the Actions tab. The trainer uses it to test the AWS login before class. You do not run it.

> Screenshot: `deploy.yml` on GitHub with the line `id-token: write` and the line `environment: production` marked.

![The deploy.yml file](../images/d9-243-deploy-yml.png)

---

## Part 3. The Actions tab: read a run

**Kitchen picture:** the Actions tab is the **order board**. Each row is one order (a run). A run has dishes (jobs). A dish has cooking steps with ticks. The log is the cook's notebook. *It stops being true here:* Re-run jobs cooks the same order with the **same recipe version** (same commit). It does not pick up newer commits.

### 3.1 Open the list of runs

1. Open the repo page. Click the **Actions** tab.
2. The main part of the page is a list of **workflow runs**. Newest is on top.
3. Each row shows: a status icon, the run name (your PR title or commit message), the workflow name, the branch, who started it, and when.

> Screenshot: the **Actions** tab with the list of runs. Mark the status icon, the workflow name and the branch.

![The Actions run list](../images/d9-257-actions-run-list.png)

### 3.2 Filter by workflow

1. Look at the left sidebar. It lists the workflows: **check**, **deploy**, **preflight**.
2. Click **deploy**. The list now shows only deploy runs.
3. Click **Actions** at the top of the sidebar to see all runs again.

You can also use the filter box above the list. Type `branch:staging` to see one branch.

> Screenshot: the left sidebar with **deploy** selected.

![The deploy workflow in the sidebar](../images/d9-267-deploy-sidebar.png)

### 3.3 What the icons mean

| Icon | Meaning |
|---|---|
| Green tick | Passed. |
| Red cross | Failed. Read the log (Part 3.5). |
| Yellow dot or yellow circle | Running now, or waiting in a queue, or **waiting for approval** on production. |
| Grey circle with a slash | **Skipped** or **Canceled**. |

A **Canceled** deploy run is normal when another merge comes right after yours. The newer run has your change too.

> Screenshot: three runs next to each other: green, red and yellow.

### 3.4 Open a run, then a job

1. Click the **name** of a run.
2. The run summary opens. At the top you see the trigger, the status and how long it took.
3. In the left sidebar, under **Jobs**, click **deploy-staging**.
4. The job page shows the list of steps. Each step has its own icon.

> Screenshot: the run summary with **Jobs** in the left sidebar.

![The run summary with the Jobs list](../images/d9-289-run-summary-jobs.png)

### 3.5 Read a step log and an error

1. Click a step name, for example **Upload and deploy**. The step opens and shows the log text.
2. Click the small arrow next to a step to close it again.
3. Find the line `DEPLOYED staging/...` in the last step. This says the server took the new release.
4. If a step has a red cross, click it. Scroll to the end of the log. The **last red lines** tell you why it failed.

How to read an error:

1. Find the first red line that starts with `FAIL`, `Error` or `error:`.
2. Read that line and the one above it.
3. Copy the line. Paste it in the class chat. Do not paste anything that looks like a key.

Example: `FAIL: bad folder name: Alice_Page`. The fix: rename your folder to use letters, numbers and `-` only.

> Screenshot: a failed step opened, with the red error line marked.

### 3.6 Re-run jobs

You can run a run again. Use it when a step failed for a reason that is not your code, like a slow network.

1. Open the run.
2. At the top right, click **Re-run jobs**.
3. Choose **Re-run failed jobs** or **Re-run all jobs**. If no job failed, the button shows only **Re-run all jobs**.
4. Leave **Enable debug logging** off. Click **Re-run jobs**.

A re-run uses the **same commit** as the first run. It does not pick up new commits. To deploy new work, merge a new PR.

If the button is grey or missing, you may not have the right to re-run. Ask the trainer.

> Screenshot: the top right of a failed run with the **Re-run jobs** menu open.

---

## Part 4. Secrets and variables

**Kitchen picture:** a **secret** is the locked recipe drawer. A **variable** is the menu board on the wall. *It stops being true here:* the owner of a real drawer can open it. A GitHub secret cannot be read back by anyone. It can only be replaced.

Open the repo page. Click **Settings**. In the left sidebar, open **Secrets and variables**. Click **Actions**.

You may not see **Settings** or this page. That is normal. The trainer shows it on the shared screen.

> Screenshot: the **Actions secrets and variables** page (trainer captures it). Hide all values.

There are two tabs:

| | Secret | Variable |
|---|---|---|
| Tab name | **Secrets** | **Variables** |
| Can you read the value after it is saved? | **No.** Nobody can. You can only replace it. | Yes. It shows as plain text. |
| In a workflow | `${{ secrets.NAME }}` | `${{ vars.NAME }}` |
| In the log | GitHub hides it as `***` | Shown as it is |
| Use it for | Things you must not show | Settings that are fine to show |

In our repo:

| Name | Type | What it holds |
|---|---|---|
| `ROLE_STAGING_ARN` | Secret | Which AWS role the staging job uses |
| `ROLE_PROD_ARN` | Secret | Which AWS role the production job uses |
| `AWS_REGION` | Variable | The AWS region name |
| `ARTIFACT_BUCKET` | Variable | The name of the private storage bucket |
| `DEPLOY_ENABLED` | Variable | The on/off switch for deploys |

### Why role ARNs are secrets

- A role **ARN** is the full AWS name of a role. It has the AWS **account number** inside it.
- This repo is **public**. Anyone can read the files and the logs.
- A secret is never printed. A variable is. So we keep the ARNs as secrets.
- Even a leaked ARN cannot log in by itself. AWS also checks who GitHub says the job is (OIDC). But we do not give the world our account number for free.

### What you can and cannot do

- You **cannot see** secret values. Not now and not ever.
- You do not need to. The workflow reads them for you.
- Never type a key or a password into a variable or a PR.

> Screenshot: the **Secrets** tab with the two names listed and the values hidden.
> Screenshot: the **Variables** tab with the three names listed.

---

## Part 5. Environments

**Kitchen picture:** an **Environment** is the head chef's pass. Only a dish with the chef's signature goes to the customer. *It stops being true here:* the rule "main only" is checked by GitHub, so a feature branch cannot even ask.

An **Environment** is a named place to deploy to. It can have rules. We have one: `production`.

The trainer shows this on the shared screen.

1. Open the repo **Settings** tab.
2. In the left sidebar, click **Environments**.
3. Click **production**.

What you see on that page:

| Setting | Our value | What it does |
|---|---|---|
| **Required reviewers** | The trainer (and assistant trainer) | A job that uses this environment stops until one reviewer approves. |
| **Prevent self-review** | Set by the trainer | If on, the person who started the run cannot approve it. |
| **Deployment branches and tags** | **Selected branches**, `main` only | Only a run on `main` can use `production`. A feature branch cannot. |

The link to the workflow file is one line: `environment: production` in the `deploy-prod` job (Part 2.4).

Why this matters: the AWS production role only trusts a job that uses the `production` environment. So a person who is **not** a reviewer can never start a production deploy.

> Screenshot: the **production** environment page with **Required reviewers** and **Deployment branches and tags** marked (trainer captures it).

---

## Part 6. Approve a production deploy

**Kitchen picture:** the head chef signs the ticket before the dish leaves the kitchen. *It stops being true here:* a paper signature can be forged. A GitHub click is tied to a signed-in person.

You do this in Lab 4. The trainer clicks. Everyone watches.

1. A PR from `staging` to `main` is approved and merged.
2. Open the **Actions** tab. A new **deploy** run on branch `main` is **yellow**. The job **deploy-prod** says **Waiting**.
3. Click the run name.
4. Find the yellow box that says the job is waiting for review. Click the button **Review deployments**.
5. In the window that opens, tick **production**. You may write a comment.
6. Click **Approve and deploy**. (The other button, **Reject**, makes the run fail.)
7. The job turns from yellow to running. Wait for the green tick.

If the Environment stops self-approval, you cannot approve a run that you started yourself.

> Screenshot: the run page with the yellow waiting box and the **Review deployments** button.

![A run waiting for approval](../images/d9-417-waiting-run.png)

This picture does not show the Review deployments button. It shows only when you are logged in.
> Screenshot: the **Review deployments** window with **production** ticked and **Approve and deploy** marked.

---

## Part 7. How to know what was deployed

**Kitchen picture:** `release.txt` is the **label on the packed box**. It says which batch is on the table. *It stops being true here:* a label is only a file. Our build script writes it, and nobody edits it by hand.

Every deploy writes a file called `release.txt`. It holds the **commit id** (a long code) that was deployed.

1. Open the site address in your browser. The trainer gives you the real address in the chat. Add `/release.txt` at the end.

```text
http://lu-staging.workshop.test/release.txt
```

2. You see one long line. Example shape: `3f1c9a2b...` (40 letters and numbers).
3. Take the **first 7 characters**.
4. On GitHub, open the **Actions** tab, then the run you want to check. The commit id is shown near the top of the run, next to the branch name.
5. Do the first 7 characters match? Then this run is what is live.

On the **Commits** list of a branch, every commit also shows its short id on the right side. Click the copy button there.

Think of it as a **parcel tracking number**. The commit id is the number. `release.txt` is the label on the box that arrived.

Your page looks old? Press `Ctrl+F5` (Mac: `Cmd+Shift+R`). Then check `release.txt` again.

> Screenshot: the browser with `release.txt` open next to the run page that shows the same 7 characters.

---

## Docs used (read on 2026-12-13)

- Workflows: https://docs.github.com/en/actions/concepts/workflows-and-actions/workflows
- Workflow syntax for GitHub Actions: https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax
- Viewing workflow run history: https://docs.github.com/en/actions/how-tos/monitor-workflows/view-workflow-run-history
- Re-running workflows and jobs: https://docs.github.com/en/actions/how-tos/manage-workflow-runs/re-run-workflows-and-jobs
- Using secrets in GitHub Actions: https://docs.github.com/en/actions/how-tos/write-workflows/choose-what-workflows-do/use-secrets
- Managing environments for deployment: https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments
- Reviewing deployments: https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/review-deployments
