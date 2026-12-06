---
layout: post
title: "This Week in Source Control: 9 December 2026"
date: 2026-12-09 10:00 +0000
description: "Releases, advisories, and articles from across version control and forges"
tags:
  - git
  - weekly
  - twisc
---

This week's version control and forge news, gathered from release feeds for source control clients and forges, the [Lobsters vcs tag](https://lobste.rs/t/vcs), Hacker News, and my boosts on [Mastodon](https://mastodon.social/@andrewnez). Package management news is in the Saturday [This Week in Package Management](/2026/12/05/this-week-in-package-management.html) roundup.

## Clients

[jj v0.48.0](https://github.com/jj-vcs/jj/releases/tag/v0.48.0) lets `jj bookmark set` and `jj bookmark move` move bookmarks backwards or sideways with a warning, which previously required `--allow-backwards`. `jj git clone` uses the remote repository's object format, SHA-1 or SHA-256, and `--object-hash` overrides it. The new working-copy commit from `jj workspace add` is created on top of the closest immutable ancestor, and the new `revsets.workspace-add` setting changes that default.

`jj git push` prompts for confirmation when `git.confirm-before-push` is set, and checks commits in `immutable()` for empty descriptions, missing authors, conflicts and private commits when they are new to the remote. Graph lines in `jj log` and the other graph commands can be coloured with the labels `graph line0` to `graph line11`. `jj run --keep-changes` keeps the changes a command made when the command fails.

[Git for Windows v2.98.0-rc0](https://github.com/git-for-windows/git/releases/tag/v2.98.0-rc0.windows.1) comes with Git v2.98.0-rc0, which was [covered last week](/2026/12/02/this-week-in-source-control.html). Its launchers, including `cmd\git.exe` and `bin\bash.exe`, start faster. Git Bash and the other bundled MSYS2 programs now start inside Windows AppContainer sandboxes such as the process containers of [Microsoft's MXC](https://github.com/microsoft/mxc), which fixes a startup failure there. Loose objects that Git freshens to protect them from garbage collection are no longer marked writable.

[lazygit v0.67.0](https://github.com/jesseduffield/lazygit/releases/tag/v0.67.0) lets the user continue, skip or abort a `git am` in progress, continue or abort a squash merge, and merge into a detached HEAD. Side panels can be resized by dragging, and views scroll sideways with a horizontal mouse wheel.

Fixes in the release cover undo and redo after cherry-picks, reverts, merges, resets and pulls, and `index.lock` errors during rebase, cherry-pick and commit. Long lists and diffs render faster and with less memory.

[go-git v6.0.0-beta.2](https://github.com/go-git/go-git/releases/tag/v6.0.0-beta.2) validates pack indexes, commit-graph files and packfiles more strictly. It rejects objects shorter than their declared size and checks pack offsets against the memory mapping. Control characters in sideband messages are masked. For SHA-256 repositories it decodes shallow updates and fixes object-format handling on push. It reads the `loose-<hash>` packs that `git maintenance` writes, and `CherryPick` is removed from the stable worktree API.

[GitVolt 2.0](https://github.com/GitVoltApp/gitvolt/releases/tag/v2.0.0) draws its UI with GPUI, the UI framework of the Zed editor, in place of Chromium. GitVolt is an MIT-licensed desktop Git client for Linux, Windows and macOS. It has a commit graph and worktree support, and does code review on GitHub, GitLab and Forgejo. According to its [site](https://gitvolt.com/), the Rust core reads with gitoxide and writes through the git command line.

In the release notes the .deb is 44 MB against 170 MB for 1.8. On the same machine 2.0 starts in a quarter to a third of the time of 1.8.1 and uses a quarter to a third of the memory.

Also out: [GitHub Desktop 3.7.2](https://github.com/desktop/desktop/releases/tag/release-3.7.2), [Mercurial 7.2.6](https://foss.heptapod.net/mercurial/mercurial-devel/-/tags/7.2.6), [go-git v5.19.4](https://github.com/go-git/go-git/releases/tag/v5.19.4).

[gitto](https://gitto.app/) is a desktop Git client for macOS, Windows and Linux that opens repositories on other machines over SSH. It reads hosts from the user's SSH config and works on the repository in place, using only git and a shell on the remote.

It also has a review view for GitHub pull requests and GitLab merge requests, including stacked pull requests, and shows the Entire agent sessions saved in a repository. gitto is paid software with a 15-day trial and a one-time licence for up to three computers.

[Git Rev News Edition 141](https://git.github.io/rev_news/2026/11/30/edition-141/) covers October and November. Its main discussion follows Ravi Mistry's patch series, merged for Git 2.98, that makes `git blame` use `.git-blame-ignore-revs` by default. Junio Hamano pointed out during review that loading a file controlled by upstream by default is a new threat vector. Later versions of the series hardened the parser and capped the file at 100 MB. They read the working tree copy, with `HEAD` as the fallback in bare repositories.

The edition also has an interview with Google Summer of Code contributor Tian Yuchen and a report on the Gerrit User Summit of 9 and 10 November, held with a JJ Mini Summit. The announcements there included a Cloud-JJ native storage backend for jj and an Apache Cassandra object database backend for JGit.

[What broke when I enabled PQC for Git and SSH](https://nordlenord.github.io/my-shared-notes/?id=f86ed9e6f4ac17225617717a5a14255f) (nordlenord) lists four problems met while requiring hybrid post-quantum key exchange for Git over HTTPS, and hybrid signatures for SSH, between a Mac and an Ubuntu server:

- Apple Git 2.54.0 uses LibreSSL 3.3.6, which lacks the X25519MLKEM768 key exchange. The author switched to the conda-forge build of Git 2.56.1, which uses OpenSSL 3.6.5.
- Ubuntu 26.10 ships OpenSSH 10.5p1, which supports only an earlier experimental form of `ssh-mldsa44-ed25519`, so both machines got OpenSSH 10.6p2.
- A background sync service with its own `PATH` launched Apple Git in place of the conda-forge build.
- Apple's built-in SSH client could not parse the new algorithm name in a shared SSH config and aborted connections to unrelated hosts. The server's settings moved to a dedicated config file.

## Forges

GitHub has [SHA-256 repositories in public preview](https://github.blog/changelog/2026-12-03-sha-256-git-repositories-are-now-in-public-preview/) on github.com and GitHub Enterprise Cloud with data residency. The hash algorithm is chosen when a repository is created, in the web interface or through the API, and is fixed from then on. Existing repositories use SHA-1.

Tooling that reads object IDs from API responses or webhooks has to handle both 40 and 64 character IDs. A REST endpoint returns a repository's hash algorithm. GitHub writes in the announcement that SHA-256 will be the default for new repositories in Git 3.0.

From 5 January 2027, [newly registered GitHub Apps and OAuth apps issue only expiring user access tokens](https://github.blog/changelog/2026-12-04-require-expiring-user-tokens-for-new-github-apps-and-oauth-apps-ga-ga/). Expiry was already the default for new apps, and the setting to opt out during registration is being removed. User access tokens for new apps expire after eight hours and are renewed with a refresh token. Tokens issued before that date are unaffected.

[Platform limits](https://github.blog/changelog/2026-12-01-upcoming-github-platform-updates-to-protect-the-customer-experience/) take effect on GitHub on the same date, each with a soft and a hard limit:

- Users per organisation: 25,000 and 50,000
- Teams per organisation: 25,000 and 50,000
- Organisations per enterprise: 500 and 1,000
- Users per enterprise: 50,000 and 100,000

At a hard limit existing users, teams and organisations are kept, and actions that would increase usage, such as adding a member, may be blocked. Accounts already above the limits may be given custom ones.

The [pull request Overview page preview](https://github.blog/changelog/2026-12-03-pull-request-overview-page-improvements-nov-16-30-public-preview/) on GitHub can update an out-of-date branch from the pull request header and remove a pull request from the merge queue. Author badges in the description show the author's relationship to the repository, such as Member, Contributor or First-time contributor. Maintainers can block or unblock the author from the sidebar.

GitHub's [focused issue timeline](https://github.blog/changelog/2026-12-03-focused-issue-timeline-in-public-preview/) is an opt-in public preview that loads more comments by default and groups related events such as a batch of label changes. Long comments and code blocks collapse to a preview. A "Mentioned in" section lists the issues and pull requests that reference the issue. The full history, including events left out of the timeline, is in the Activity panel.

The [rebuilt command palette](https://github.blog/changelog/2026-12-01-a-rebuilt-command-palette-is-now-generally-available/) on GitHub is generally available after five years in feature preview. It opens with Ctrl+K or Command+K and searches across repositories, issues, pull requests, files, projects, discussions, users and teams. Typing `>` switches to a command mode for actions such as creating an issue or repository.

Tangled has [private repositories in alpha](https://tangled.org/blog/private-alpha/) (Akshay, Tangled), open to a limited number of users through a channel on the Tangled Discord.

Pushin, a Git forge at pushin.eu, [added a second SSH endpoint on port 2222](https://pushin.eu/blog/2026-12-04-post-quantum-ssh) that accepts hybrid `mldsa44-ed25519` user keys and presents a host key of the same type. The Pushin team cites the NSA's 2 December advisory on moving to post-quantum cryptography. Clients need OpenSSH 10.6 or newer.

Pushin runs on Elixir with Erlang/OTP 29, whose SSH implementation supports hybrid key exchange through `mlkem768x25519-sha256` but has no ML-DSA authentication. The new endpoint uses the Rust part of Pushin's Git engine, with the `mldsa44-ed25519` support that RustCrypto and russh merged this week. Port 22 accepts the same key types as before.

[Gitea Wrapped](https://blog.gitea.com/release-of-gitea-wrapped/) (bircni, Gitea Blog) is a year-in-review for Gitea accounts in the style of Spotify Wrapped. It covers contributions, commits, top repositories, pull requests, reviews, issues and Gitea Actions runs. gitea.com users sign in at [wrapped.gitea.com](https://wrapped.gitea.com), and other instances can run it with Helm or a container image against Gitea 28 or newer.

Gitea Wrapped requests read access only and stores results encrypted. Private repository names appear on the share card when the user opts in.

[Private vulnerability reporting is reshaping open source security on GitHub](https://github.blog/security/vulnerability-research/private-vulnerability-reporting-is-reshaping-open-source-security-on-github/) (Jonathan Evans, GitHub Blog) counts 85,520 private vulnerability reports submitted from January to August 2026, 8.4 times the total for all of 2025. More than 1.90 million public repositories have the feature enabled.

Maintainers accepted 21,323 reports in that period and closed 29,934 without acceptance. Reports waiting for triage rose from 6,256 at the end of 2025 to 40,440 at the end of August. In August the top 1% of reporters submitted 29.8% of reports.

[Post-Quantum GitHub SSH](https://bauer.codes/post/2026/12/post-quantum-github-ssh/) (bauer.codes) is a step-by-step guide to SSH settings for GitHub, based on [Filippo Valsorda's analysis](https://words.filippo.io/nsa-advisory/) of the NSA advisory. For key exchange, a `KexAlgorithms` line for `github.com` selects the hybrid `mlkem768x25519-sha256`, which GitHub [has offered since 22 September](https://github.blog/changelog/2026-09-22-security-improvements-for-ssh/). GitHub has no post-quantum key type for authentication, and the guide has the reader generate an ECDSA P-384 key to replace Ed25519 for authentication and commit signing.

Send links for next week to [@andrewnez@mastodon.social](https://mastodon.social/@andrewnez).
