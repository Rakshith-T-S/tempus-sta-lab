# Instructor: publish and validate the repository

## A. Publish on GitHub (public, cloneable by anyone)

1. Sign in at https://github.com → **New repository**
   - Name: `tempus-sta-lab`, Visibility: **Public**
   - Do **not** add README / license / .gitignore (the repo already has them)
2. On your own computer (with git installed):

```bash
# Get the repository from the downloaded bundle
git clone tempus-sta-lab.bundle tempus-sta-lab
cd tempus-sta-lab

# Point it at your new GitHub repo and push
git remote remove origin
git remote add origin https://github.com/<YOUR_USER>/tempus-sta-lab.git
git branch -M main
git push -u origin main
git push origin --tags
```

GitHub asks for a username and a **Personal Access Token** (not your password):
GitHub → Settings → Developer settings → Personal access tokens → generate one
with `repo` scope, paste it when prompted for the password.

3. Replace `<ORG_OR_USER>` in `README.md` with your user name, then:

```bash
sed -i 's/<ORG_OR_USER>/<YOUR_USER>/g' README.md
git commit -am "Set clone URL"
git push
```

4. Test as a student would:

```bash
cd /tmp && git clone https://github.com/<YOUR_USER>/tempus-sta-lab.git && ls tempus-sta-lab
```

The included GitHub Action runs the tool-free checks on every push
(Actions tab). Tempus itself cannot run on GitHub.

## B. GitLab alternative

Create a blank public project `tempus-sta-lab`, then use the same commands with
`git remote add origin https://gitlab.com/<YOUR_USER>/tempus-sta-lab.git`.

## C. No internet on the lab server

Copy `tempus-sta-lab.bundle` to a shared path; students run:

```bash
git clone /shared/path/tempus-sta-lab.bundle ~/tempus-sta-lab
```

Or host it on the server for everyone:

```bash
git clone --bare tempus-sta-lab.bundle /shared/git/tempus-sta-lab.git
chmod -R a+rX /shared/git/tempus-sta-lab.git
# students:
git clone /shared/git/tempus-sta-lab.git ~/tempus-sta-lab
```

## D. Validate on YOUR Tempus before the class (important)

These scripts were not run on Tempus during preparation. Do this once:

```bash
source <college cadence setup>
which tempus
git clone <your repo url> && cd tempus-sta-lab
./run_lab.sh baseline slow
grep -iE "error|unresolved|not annotated|unknown" reports/baseline_slow_T1.50/tempus.log
./run_all.sh
```

Check:
- no ERROR, no unresolved cells, SPEF nets annotated
- baseline: setup on `u_setup/D` negative at slow; hold on `u_hold/D` negative at fast
- both_fixed: both positive
- approximate expected values (hand estimates, not Tempus output):
  baseline setup ~ -0.5 ns (slow), hold ~ -0.08 ns (fast);
  fixed setup ~ +0.4 ns, fixed hold ~ +0.08 ns

If a command is unknown on your release (`help <cmd>` in Tempus), fix
`scripts/run_tempus.tcl`, commit and push — students just `git pull`.
Optionally commit your validated reports into `docs/reference_reports/`
(remove that folder from `.gitignore` rules if needed) so students can compare.

## E. Tagging a version for the class

```bash
git tag -a class-2024-session1 -m "Version used in class"
git push origin --tags
# students can pin: git clone --branch class-2024-session1 <url>
```
