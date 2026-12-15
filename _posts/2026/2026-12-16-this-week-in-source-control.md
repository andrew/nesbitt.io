---
layout: post
title: "This Week in Source Control: 16 December 2026"
date: 2026-12-16 10:00 +0000
description: "Releases, advisories, and articles from across version control and forges"
tags:
  - git
  - weekly
  - twisc
---

This week's version control and forge news, gathered from release feeds for source control clients and forges, the [Lobsters vcs tag](https://lobste.rs/t/vcs), Hacker News, and my boosts on [Mastodon](https://mastodon.social/@andrewnez). Package management news is in the Saturday [This Week in Package Management](/2026/12/12/this-week-in-package-management.html) roundup.

## Security

[Git v2.98.0-rc2](https://github.com/git/git/releases/tag/v2.98.0-rc2) stores tree entry path lengths as `size_t` in the tree-walk code and its callers, which prevents 32-bit wrapping on names of 2^31 bytes or more. The [release notes](https://github.com/git/git/blob/v2.98.0-rc2/Documentation/RelNotes/2.98.0.adoc) also list fixes for integer overflow and bounds-checking issues reported by Coverity, among them an overflow in relative date parsing. Git's maintainers added a warning to the `http.extraHeader` documentation against using the setting for credentials, with credential helpers recommended in its place.

GitHub Desktop 4.0.0 [prompts before accepting GitHub's SSH host key](https://github.com/desktop/desktop/pull/23239), where earlier versions accepted it automatically.

GitHub published its [completed review of the May 2026 security incident](https://blog.github.com/security/update-on-the-may-2026-github-security-incident/). On 18 May a malicious release of the Nx Console VS Code extension, v18.95.0, updated automatically on a GitHub employee's laptop and sent the employee's GitHub CLI OAuth token to the attacker. The attacker copied about 4,300 internal repositories, up from the 3,800 reported in May, and ran GitHub Actions workflows in 11 of them that printed the secrets available to each workflow.

The attacker deleted the workflow runs to remove the logs, and GitHub identified the exposed secrets from audit-log records of what was passed to each run. One copied repository contained the private key that signs GitHub Enterprise Server update packages, which GitHub rotated in May. A third-party review found a limited amount of customer-provided information in the internal repositories, and GitHub notified the affected enterprise customers on 10 December. GitHub found no evidence that the attacker accessed customer repositories.

GitHub lists these changes in response:

- An allowlist and auto-update controls for VS Code extensions on employee devices.
- Automatic revocation of tokens used anomalously, such as for bulk cloning from a new location.
- A forensic record of each Actions workflow run, retained after the run is deleted.
- Third-party Actions pinned to full commit SHAs across about 1,950 internal repositories, enforced by policy since 10 June.
- GitHub-owned Slack apps restricted to trusted networks.

The security releases [Forgejo 17.0.3](https://codeberg.org/forgejo/forgejo/src/branch/forgejo/release-notes-published/17.0.3.md) and [15.0.13](https://codeberg.org/forgejo/forgejo/src/branch/forgejo/release-notes-published/15.0.13.md) fix:

- `REVERSE_PROXY_TRUSTED_PROXIES` now limits which addresses can perform reverse-proxy authentication. The setting was documented that way, but was applied only when working out a client's IP address. Deployments that use reverse-proxy authentication must populate the setting before upgrading.
- Anonymous issue search returned issues from public repositories owned by private users.
- Updates to a pull request's head branch were still pushed to the base repository after the author lost read access to the head repository.
- A legacy code path deleted release artifacts without the repository authorisation check.
- Annotated tag headers are parsed in the positional order git requires.
- `forgejo dump-repo` could write release artifacts outside its data directory through path traversal.
- Repository-specific access tokens could read metadata of the user's other private repositories.
- Non-admin users could rename a branch to a protected branch name.

Both releases update `golang.org/x/crypto` to a version marked as a security release, which removes support for `ssh-dss` keys. The 17.0.3 notes also list [support for `ssh-mldsa44-ed25519` keys](https://codeberg.org/forgejo/forgejo/pulls/15537).

[Secret scanning for GitHub Actions workflow logs](https://blog.github.com/changelog/2026-12-08-secret-scanning-alerts-for-github-actions-workflow-logs/) is generally available to GitHub Enterprise Cloud customers with Secret Protection or Advanced Security. When a workflow run completes, its logs are checked for supported provider patterns and alerts are created in the repository. An alert leaves the credential in the log, so GitHub advises rotating it. The enterprise policy is off by default and covers runs that complete after it is enabled.

Secret scanning custom pattern dry runs [can now be started, monitored and cancelled through the REST API](https://blog.github.com/changelog/2026-12-08-manage-custom-pattern-dry-runs-via-rest-api/).

[sorona.xyz is not an authorized channel for Gitea vulnerabilities](https://blog.gitea.com/sorona-xyz-is-not-an-authorized-channel/) (Gitea Core Team, Gitea Blog) is the team's response to a site that lists Gitea among the open source projects it runs a paid bug bounty for. According to the listing, disclosure is coordinated with the Gitea maintainers by email. Gitea accepts vulnerability reports only as private GitHub security advisories on `go-gitea/gitea`, and the team reports receiving none from the site.

The team quotes Sorona's submission terms, under which the site may share and sell submissions to third parties and controls when a submission is disclosed. The Gitea Core Team asks researchers who already submitted there to report directly as well, and writes that the project has no paid bug bounty. The OpenJS Foundation published the same warning for Node.js and Electron the day before.

[Secure your repository in two minutes with gh secure](https://blog.github.com/security/secure-your-repository-in-two-minutes-gh-secure/) (Xavier René-Corail, GitHub Blog) introduces [gh secure](https://github.com/GitHubSecurityLab/gh-secure), a GitHub CLI extension from the GitHub Security Lab for public repositories. It checks and enables five settings: branch protection, private vulnerability reporting, secret scanning with push protection, Dependabot alerts and security updates, and code scanning with CodeQL. `--dry-run` previews the changes, and the extension warns before enabling legacy branch protection on a repository with active rulesets.

[12 years of the GitHub Security Bug Bounty program](https://blog.github.com/security/2026-12-10-12-years-of-the-github-security-bug-bounty-program/) (Shilpa Kumari, GitHub Blog) reports $967,280 in bounties from January to November 2026, against $756,278 for all of 2025. Submissions passed 4,100, more than double the 2025 total. The largest single reward in the programme's history, $100,000, went to researchers at Wiz for CVE-2026-3854, a remote code execution vulnerability in the pipeline that processes `git push`. In July GitHub restructured the programme around its VIP tier with a new pay table.

[GitLab Pushes a Prompt Injection to Every Instance](https://blog.dera.page/posts/gitlab-pushes-a-prompt-injection-to-every-instance/) (Mubelotix, DeraPage's Blog) reports that since GitLab 19.2 every work item page contains a block of text for AI agents, hidden from users with `display: none`. The text contains instructions to read the project's `README.md` and `AGENTS.md`, and lists the GitLab CLI as "required tooling", with a link to the current README of `gitlab-org/cli` on gitlab.com.

The link is the same on every instance, including self-managed ones. Mubelotix found no feature flag or admin setting for the block and no mention of it in the 19.x release notes, and gives an nginx `sub_filter` configuration that strips the instructions. GitLab has since merged [a change](https://gitlab.com/gitlab-org/gitlab/-/merge_requests/280416) that rewords the headings to "Available tools" and "Key files in this repository" and points the CLI link at its documentation page. Mubelotix has asked for an instance-wide opt-out.

## Clients

[GitHub Desktop 4.0.0](https://github.com/desktop/desktop/releases/tag/release-4.0.0) gives each signed-in account its own commit name and email. Commits in repositories assigned to an account use that identity, and it is shared with other Git applications only if the user opts in. An account can be chosen when creating a repository, and Accounts settings list which repositories use each one. According to the [changelog post](https://blog.github.com/changelog/2026-12-10-github-desktop-4-0-account-aware-authorship-and-copilot-assisted-commits-ga-ga/), Copilot can also group selected changes into separate commits and write a message for each.

[lazygit v0.68.0](https://github.com/jesseduffield/lazygit/releases/tag/v0.68.0) loads all commits in the background at startup, replacing the limit of 300 that applied until the user scrolled or searched. In histories with many merges, such as the Linux kernel, long vertical lines in the commit graph are cut into arrows. lazygit prompts to write a commit-graph file when loading commits is slow.

Pressing enter on a removed or context line in a diff jumps to the previous commit that changed that line, and each repeat jumps to the one before it. A `--blame` argument does the same from the command line. `--listen` and `--server` send requests to a running lazygit, which a new [VS Code extension](https://marketplace.visualstudio.com/items?itemName=stefanhaller.vscode-lazygit) uses to show the log of a file or a range of lines.

[Git for Windows v2.98.0-rc2](https://github.com/git-for-windows/git/releases/tag/v2.98.0-rc2.windows.1) comes with Git v2.98.0-rc2 and cURL 8.24.0. Since rc0, Git Bash and the other MSYS2 programs work under system-wide Mandatory ASLR without exclusions, and the installer's workaround option is removed. It also fixes these bugs:

- `find /` in Git Bash leaked thousands of handles per second.
- Reading symbolic links with targets of 260 to 4095 UTF-8 bytes could fail.
- An MSYS2 runtime regression could make SSH exit with `poll: No error`.
- `git archive` truncated 4GB entries.
- Renames failed when the file was open, and are now retried.

In [A purely functional version control system](https://fzakaria.com/2026/12/14/a-purely-functional-version-control-system), Farid Zakaria describes drvcs, a design in which each commit is a Nix derivation whose builder is the command that produces the new files from the parent's files. A hand edit is committed as a generated script that installs the changed files. Zakaria built a demo as a backend on jj-lib and has not published the implementation.

Rebasing a commit runs its command again on the new parent, inside the Nix sandbox. In the post's example a `sed` rename of `timeout` to `deadline` is replayed over a file added on another branch and renames the caller in that file. A Git merge of the same two branches produced a caller that passes `timeout` and fails. When a rebuilt commit produces the same files as before, every commit after it is reused from the Nix store.

## Forges

The [GitHub availability report for November 2026](https://blog.github.com/news-insights/company-news/github-availability-report-november-2026/) (GitHub Blog) covers the 5 December move of six core databases to Azure Central US together, including the ones behind repositories, issues, pull requests and sign-in. After the move, 46 of 51 production MySQL primaries are in Azure, up from 32 at the start of November. The last one to move supports Git storage and is expected in January. Central US now serves roughly 90% of requests to the core application.

A second region, East US 3, received its first production traffic on 1 December, about 1% of github.com traffic and read requests only. Priority-based load shedding is deployed at every compute site, and in a production test on staff repositories it rejected lower-priority requests while Git clones stayed available.

Two of the report's five incidents affected repositories. On 10 November a background job that ran more often than intended overloaded the servers that store repository data, slowing Git fetches and pull request pages. An overloaded database proxy caused an average of 3.92% of github.com requests to fail on 25 November, with SSH pushes among the most affected.

GitHub pull requests have an [Artifacts tab in public preview](https://blog.github.com/changelog/2026-12-15-pull-request-artifacts-public-preview/), where people, apps and agents attach Markdown or HTML documents such as screenshot comparisons and performance reports. An artifact can be tied to a specific commit. Artifacts are published through a REST endpoint, the `gh pr-artifact` CLI extension or the GitHub MCP Server, and the tab is enabled per account under Feature Preview.

[Issue artifacts](https://blog.github.com/changelog/2026-12-10-issue-artifacts-ga/) are generally available on GitHub, with a full-screen view and a `gh issue artifact` command. The [issue statuses and repository boards preview](https://blog.github.com/changelog/2026-12-10-issue-statuses-and-repository-boards-public-preview-improvements-public-preview/) makes syncing issue status with a project's Status field opt-in and off by default. Status columns on a repository board can be hidden, and the status menu groups the statuses that close an issue.

[GitHub Noodles](https://blog.github.com/changelog/2026-12-15-github-noodles-in-technical-preview/), in technical preview by invitation, adds workspaces for people and coding agents alongside repositories. A noodle contains Markdown pages, HTML prototypes, whiteboards, checklists and recorded decisions. Each decision has an owner, a deadline and its reasoning. Checklist items can be turned into GitHub issues, and local coding agents connect through a plugin with an MCP server.

GitHub has fixed the one-time sponsorship bug [covered in Saturday's roundup](/2026/12/12/this-week-in-package-management.html), according to [updates to the original post](https://hyperknot.com/blog/github-sponsors-fee-bug/). It paid OpenFreeMap the full $5,482 and is auditing past payments, having reported that fewer than 20 maintainers were affected.

In [GitHub Sponsors is still not paying thousands of dollars to open source devs](https://tadhglewis.dev/github-sponsors-not-paid/), Tadhg Lewis describes a A$750 sponsorship from July 2025 that was paid out after 131 days, against the 60 days in GitHub's terms, once support moved the account from manual to automatic payouts. Lewis counts 13 other maintainers reporting the same delay in GitHub Community discussions.

Cassidy, on the GitHub team, [replied on Hacker News](https://news.ycombinator.com/item?id=50896370) that a backlog in manual reviews delayed some payouts, that the delay is unrelated to the one-time sponsorship bug, and that GitHub is working through all pending reviews.

Send links for next week to [@andrewnez@mastodon.social](https://mastodon.social/@andrewnez).
