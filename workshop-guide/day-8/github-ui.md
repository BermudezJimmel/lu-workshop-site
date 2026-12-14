# Day 8: GitHub screen guide

This guide shows you **where to click** on github.com. Use it next to the main [Day 8 guide](README.md).

How to use it:

- Do the steps in order. Each step has a number.
- Words in **bold** are the exact names you see on the screen.
- Lost? Find your screen name in the list below, then ask in the class chat.
- A line that starts with `> Screenshot:` is a picture the trainer adds to the class slides.

| Part | Screen | Used in |
|---|---|---|
| 1 | The repo page | Lab 2 |
| 2 | Your profile and SSH keys | Lab 1 |
| 3 | The collaborator invite | Pre-work |
| 4 | Open a pull request | Lab 4 |
| 5 | The pull request page | Lab 5 |
| 6 | When a push is refused | Lab 6 |

> Screenshots are marked in this file. If a button looks different on your screen, GitHub may have changed it. Tell the trainer. Use the name you see.

Docs were read on 2026-12-13. The links are at the end.

---

## Part 1. The repo page

Open `https://github.com/BermudezJimmel/lu-workshop-site` in your browser.

> Screenshot: the full repo page. Draw a box around the tab row, the branch dropdown, the file list, the **Code** button and the README.

![The repo page](../images/d8-31-repo-page.png)

### 1.1 The tabs

Look at the row of tabs under the repo name.

| Tab | What it is | Do you use it? |
|---|---|---|
| **Code** | The files. This is the page you are on. | Yes |
| **Issues** | A to-do list and bug list. | Not today |
| **Pull requests** | All open requests to merge a branch. | Yes |
| **Actions** | The robot that builds and deploys. Day 9. | Day 9 |
| **Settings** | Rules for the repo. | The trainer only |

If you do not see **Settings**, that is normal. Only the owner sees it. Some tabs may sit under a **...** (three dots) menu on a small screen.

> Screenshot: the tab row. Mark **Code**, **Pull requests** and **Actions**.

![The tab row](../images/d8-47-tab-row.png)

### 1.2 The branch dropdown

1. Look just above the file list. Find the button with a branch name on it. It says `main` at first.
2. Click it. A list of branches opens.
3. Click `staging`. The file list changes to show the `staging` branch.
4. Look at the button again. It now says `staging`. **Always check this name before you read or copy files.**

> Screenshot: the branch dropdown open, with `main` and `staging` in the list.

![The branch dropdown](../images/d8-56-branch-dropdown.png)

### 1.3 The file list and the README

1. The file list shows folders and files. Click a folder name to open it.
2. Click `participants`. You see one folder per person.
3. Click the repo name at the top to go back.
4. Scroll down under the file list. The **README** shows. This is the file `README.md`, drawn as a page.

> Screenshot: the file list, with the `participants` folder and the README below it.

![The file list](../images/d8-65-file-list.png)

### 1.4 The Code button: get the clone URL

You need this URL in Lab 2.

1. Above the file list, click the green **Code** button.
2. A box opens. Click the tab **SSH** to see the SSH address. Click the tab **HTTPS** to see the HTTPS address.
3. Click the copy button next to the address.

| Tab | Looks like | Use it when |
|---|---|---|
| **SSH** | `git@github.com:BermudezJimmel/lu-workshop-site.git` | Your SSH key works (Lab 1, Option A). Recommended. |
| **HTTPS** | `https://github.com/BermudezJimmel/lu-workshop-site.git` | SSH is stuck after 5 minutes (Lab 1, Option B). |

Then run the clone command in your terminal. Use the address you copied.

```bash
git clone <PASTE-THE-ADDRESS-HERE>
```

> Screenshot: the **Code** box open with the **SSH** tab selected and the copy button marked.

![The Code box](../images/d8-86-code-box-no-ssh-tab.png)

This picture does not show the SSH tab. Logged out, only HTTPS and GitHub CLI show.

---

## Part 2. Your profile and the SSH keys page

You add your **public** key here. The public key file ends with `.pub`. Never share the other file (the private key).

1. Copy your public key. This prints it so you can select and copy it.

```bash
cat ~/.ssh/id_ed25519.pub
```

2. In the top right corner of any GitHub page, click your **profile picture**.
3. In the menu, click **Settings**. This is your own account settings. It is not the repo **Settings** tab.
4. In the left sidebar, find the **Access** section. Click **SSH and GPG keys**.
5. Click the green button **New SSH key**.
6. In **Title**, type a name for this computer. Example: `my laptop`.
7. For **Key type**, leave **Authentication Key**.
8. In **Key**, paste the line you copied. It starts with `ssh-ed25519`.
9. Click **Add SSH key**.
10. If GitHub asks for your password or a code, enter it. This is normal.

Check it. Run this in your terminal.

```bash
ssh -T git@github.com
```

Expected: `Hi <username>! You've successfully authenticated, but GitHub does not provide shell access.`

> Screenshot: the profile picture menu with **Settings** marked.
> Screenshot: the **SSH and GPG keys** page with **New SSH key** marked.
> Screenshot: the **Add new SSH key** form, filled in. Hide most of the key text.

---

## Part 3. Accept the collaborator invite

The trainer adds you to the repo before class. You get an email from GitHub. Without it you cannot push.

1. Open the email from GitHub. It says you are invited to collaborate on `BermudezJimmel/lu-workshop-site`.
2. Click the link in the email. A GitHub page opens. Sign in if asked.
3. Click **Accept invitation**.
4. You land on the repo page. Check that you see the **Code** tab and the repo name.

No email? Open `https://github.com/BermudezJimmel/lu-workshop-site/invitations` while you are signed in. Tell the trainer if the page is empty.

> Screenshot: the invitation page with **Accept invitation** marked.

---

## Part 4. Open a pull request

Do this after you push your branch (Lab 4).

```bash
git push -u origin "feature/$U-hello"
```

### 4.1 Start from the banner

1. Open the repo page. Click the **Code** tab.
2. Look above the file list. A yellow banner says your branch had recent pushes. Click **Compare & pull request**.
3. No banner? Click the **Pull requests** tab. Click **New pull request**. Then pick your branch in the **compare** list.

> Screenshot: the yellow banner with **Compare & pull request** marked.

### 4.2 Base and compare

The page "Open a pull request" shows two branch buttons. They are the most common place to make a mistake.

| Name on screen | Means | Today it must be |
|---|---|---|
| **base** | Where your work will go. | `staging` |
| **compare** | Your branch. | `feature/<username>-hello` |

1. Click the **base** button. Choose `staging`. The default is `main`. **Change it.**
2. Check that **compare** shows your own branch.
3. Check the line under the buttons. It should say **Able to merge**. A green tick means no conflict.

> Screenshot: the open-PR page with **base: staging** and **compare: your branch** marked.

![The open pull request page](../images/d8-168-open-pr-page.png)

### 4.3 Title and description

1. In the title box, type a short sentence that starts with a verb. Example: `Add alice page`.
2. In the description box, write one or two lines. Say what you changed. Example: `Adds participants/alice/index.html.`
3. Do not paste a secret, a key or a phone number. This repo is public.

### 4.4 Create

1. Click the green **Create pull request** button.
2. The PR page opens. Copy the address from the browser bar. Send it to your buddy in the class chat.

> Screenshot: the title, the description and the **Create pull request** button.

---

## Part 5. The pull request page

### 5.1 The four tabs

Look at the row under the PR title.

| Tab | What you see |
|---|---|
| **Conversation** | The description, comments, reviews, the checks box and the merge box. |
| **Commits** | The list of commits in this PR. |
| **Checks** | Results of the automatic check. A green tick is good. A red cross means do not approve yet. |
| **Files changed** | The exact lines that changed. Red is removed. Green is added. |

> Screenshot: the PR page with the four tabs marked.

![The pull request tabs](../images/d8-198-pr-tabs.png)

### 5.2 Review your buddy's PR

1. Open your buddy's PR. Click **Files changed**.
2. Read the files. Check three things: only their own folder changed, no secret, the page looks right.
3. To comment on one line, move your mouse over that line. A blue **+** shows at the left. Click it.
4. Type your comment. Click **Add single comment**. Or click **Start a review** to save it for later.
5. When you finish reading, click the green **Review changes** button, at the top right of the files.
6. Type one sentence in the box. Then choose one of these:

| Choice | Use it when |
|---|---|
| **Comment** | You have a note, but you do not approve or reject. |
| **Approve** | The change is good. This counts as the 1 approval the rule needs. |
| **Request changes** | The change must be fixed first. |

7. Click **Submit review**.

You cannot approve your own PR. The **Approve** choice is grey on your own PR. This is normal.

> Screenshot: **Files changed** with the blue **+** on one line and a comment box open.
> Screenshot: the **Review changes** box with **Comment**, **Approve**, **Request changes** and **Submit review** marked.

### 5.3 The merge box

Scroll to the bottom of the **Conversation** tab. The merge box tells you if you may merge.

| What you see | Meaning |
|---|---|
| Green tick, **All checks have passed** | The automatic check is green. |
| **Review required** or **At least 1 approving review is required** | You need one approval first. The merge button stays grey. |
| Green button **Merge pull request** | You may merge. |

To merge your own PR, after your buddy approved:

1. Click **Merge pull request**.
2. Click **Confirm merge**.
3. The box turns purple and says **Merged**.
4. Click **Delete branch**. This deletes the branch on GitHub only. Your files on your computer stay.

> Screenshot: the merge box before approval (grey button) and after approval (green button).
> Screenshot: the purple **Merged** box with **Delete branch** marked.

![A merged pull request](../images/d8-240-merged-box.png)

This picture does not show the Delete branch button. It shows only when you are logged in.

### 5.4 Why only "Merge commit"

You may see a small arrow next to the merge button. In this repo the trainer allows **only one** way to merge: a **Merge commit**. Do not look for Squash or Rebase.

- Squash and Rebase make **new commits with new ids**.
- Then `staging` and `main` no longer share the same history.
- The next PR from `staging` to `main` then shows old changes again, and can show a conflict that is not real.
- A Merge commit keeps the history as it was. It is the safe choice for a shared repo like this.

After you merge, update your computer.

```bash
git switch staging
git pull
```

---

## Part 6. When a push is refused (branch protection)

`main` and `staging` are protected. A direct push is refused. In Lab 6 you try it on purpose.

```bash
git push origin main
```

You see text like this. The exact words can change a little.

```text
remote: error: GH006: Protected branch update failed for refs/heads/main.
remote: error: Changes must be made through a pull request.
 ! [remote rejected] main -> main (protected branch hook declined)
error: failed to push some refs to 'github.com:BermudezJimmel/lu-workshop-site.git'
```

How to read it:

1. `GH006` and `Protected branch update failed`: the rule stopped you.
2. `Changes must be made through a pull request`: this tells you what to do. Make a branch. Open a PR.
3. `remote rejected`: GitHub said no. Nothing changed on GitHub.

This is good. The rule works. Your files on your computer still have the test commit. Lab 6 shows how to remove it.

On github.com you can see the rule too (the trainer shows it on the shared screen): **Settings**, then **Branches** (or **Rules**), then the rule for `main`.

> Screenshot: the terminal with the red `GH006` message.
> Screenshot: the trainer's branch rule page for `main` (trainer captures it).

---

## Docs used (read on 2026-12-13)

- Creating a pull request: https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/proposing-changes-to-your-work-with-pull-requests/creating-a-pull-request
- Reviewing proposed changes in a pull request: https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/reviewing-changes-in-pull-requests/reviewing-proposed-changes-in-a-pull-request
- Merging a pull request: https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/incorporating-changes-from-a-pull-request/merging-a-pull-request
- Adding a new SSH key to your GitHub account: https://docs.github.com/en/authentication/connecting-to-github-with-ssh/adding-a-new-ssh-key-to-your-github-account
- Cloning a repository: https://docs.github.com/en/repositories/creating-and-managing-repositories/cloning-a-repository
- About protected branches: https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches
