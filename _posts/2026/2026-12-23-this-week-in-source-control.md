---
layout: post
title: "This Week in Source Control: 23 December 2026"
date: 2026-12-23 10:00 +0000
description: "Releases, advisories, and articles from across version control and forges"
tags:
  - git
  - weekly
  - twisc
---

This week's version control and forge news, gathered from release feeds for source control clients and forges, the [Lobsters vcs tag](https://lobste.rs/t/vcs), Hacker News, and my boosts on [Mastodon](https://mastodon.social/@andrewnez). Package management news is in the Saturday [This Week in Package Management](/2026/12/19/this-week-in-package-management.html) roundup.

## Security

[GitHub Desktop 4.0.1](https://github.com/desktop/desktop/releases/tag/release-4.0.1) requests short-lived tokens for new sign-ins on GitHub Enterprise Server 3.23 and later. Links that open in the browser now go through [a separate code path](https://github.com/desktop/desktop/pull/23375) from native application actions. The main process validates each destination as an absolute HTTP or HTTPS URL and rejects URLs that contain credentials, whitespace or control characters. The release also fixes Git operations that hung on foreground auto-maintenance repacks.

[go-git v5.19.5](https://github.com/go-git/go-git/releases/tag/v5.19.5) updates `golang.org/x/net` to v0.64.0, a bump marked as a security update, and fixes two bugs in resolving packfile deltas.

Git 2.98.0 adds [gitsecurityboundary(7)](https://github.com/git/git/blob/v2.98.0/Documentation/gitsecurityboundary.adoc), a reference for what counts as a security vulnerability in Git. Cloning an untrusted repository and inspecting it with commands such as `git log` is considered safe. Repository configuration and hooks are outside that guarantee, so a repository received as an archive or filesystem copy should be cloned with `git clone --no-local` before other Git commands are run on it. The hardening in this release was in [last week's roundup](/2026/12/16/this-week-in-source-control.html).

On 22 December Codeberg [reported](https://social.anoxinon.de/@Codeberg/117831508891479730) that a Forgejo contributor found and used a security exploit against the Forgejo organisation on Codeberg, and that the effect was limited to that organisation. [A commit](https://codeberg.org/forgejo/forgejo/commit/c22889bd39944392f81d00c0c02f348f86350047) in the Forgejo repository from the same day, authored as `someone` with the message `:3`, modifies `README.md`. Codeberg has disabled Forgejo Actions until a fix is deployed.

Forgejo's maintainers [describe the vulnerability](https://floss.social/@forgejo/117831604053194879) as exploitable through Forgejo Actions by a signed-in user. Until a fix is released they recommend that instances disable Actions by setting `ENABLED=false` in the `[actions]` section of the configuration.

In [Security Incident: Update on Redis development systems and software releases](https://redis.io/blog/security-incident-redis-development-systems-122026/) on the Redis Blog, Riaz Lakhani reports that on 14 December an attacker used compromised GitHub tokens to add malicious workflows to public and internal Redis repositories. The workflows ran in internal repositories and exposed credentials. In the public Redis Search, RedisJSON and Redis Time Series repositories GitHub held them for approval, and none were approved.

Redis revoked the tokens the same day and disabled GitHub Actions in the nine public repositories that contained malicious workflow files. It replaced the signing keys for the APT and RPM repositories at packages.redis.io, so anyone installing from there needs the new key. Signatures are now generated in AWS KMS, outside GitHub Actions. Redis's review found that the attacker modified no software releases, and that backups of 26 entry-level customer databases were exposed.

[GitHub CLI 2.108.0](https://github.com/cli/cli/releases/tag/v2.108.0) fixes two advisories, both rated low:

- [GHSA-jxhj-jfw3-9f2v](https://github.com/cli/cli/security/advisories/GHSA-jxhj-jfw3-9f2v): `gh codespace cp` could treat a local source filename beginning with `-` as an `scp` option.
- [GHSA-pm92-hqc9-6v6p](https://github.com/cli/cli/security/advisories/GHSA-pm92-hqc9-6v6p): a manifest committed to a script extension could redirect `gh extension upgrade` into a different installed extension.

From the same release, `gh auth login` through the browser device flow [requests expiring OAuth tokens by default](https://blog.github.com/changelog/2026-12-16-github-cli-expiring-tokens-by-default-for-new-logins-ga/) and refreshes them automatically. Existing credentials change only when the user signs out with `gh auth logout` and signs in again. Expiring tokens work on github.com, ghe.com and GitHub Enterprise Server 3.23 and later, and `--no-expiring` requests a non-expiring token. GitHub advises that scripts call `gh auth token` on each use, because only the copy that `gh` manages is refreshed.

[Gitea 28.5.0](https://blog.gitea.com/release-of-28.5.0/) fixes 22 CVEs, 17 of them credited to Anthropic as reporter. Among them:

- [CVE-2026-72504](https://github.com/go-gitea/gitea/security/advisories/GHSA-8g5w-8wjf-8gmg), rated high: a push mirror's LFS sync wrote into the server's file system and followed symbolic links. A regular user could overwrite a git hook of their own repository and run commands as the Gitea system user.
- [CVE-2026-21390](https://github.com/go-gitea/gitea/security/advisories/GHSA-h7hj-v87w-vjf4): a mirror or migration address with a scheme and no host, such as `http:/path`, was used as a local path. A regular user could copy another user's private repository into their own account.
- [CVE-2026-78035](https://github.com/go-gitea/gitea/security/advisories/GHSA-3cvh-6hw9-9g7w): anonymous visitors could download the Terraform state of public users and organisations.
- [CVE-2026-154305](https://github.com/go-gitea/gitea/security/advisories/GHSA-55cc-42g6-4gp4): Gitea counted existing approvals after a push that reverted target-branch changes or dropped files from the pull request, so changes pushed after review could be merged into a protected branch.
- [CVE-2026-155477](https://github.com/go-gitea/gitea/security/advisories/GHSA-jwwc-7pgw-gvf4): a used TOTP passcode could be replayed with added whitespace.
- [CVE-2026-154332](https://github.com/go-gitea/gitea/security/advisories/GHSA-549q-98gr-wv73): under the Collaborator trust models, SSH-signed commits from users who are not collaborators were shown as trusted.
- [CVE-2026-154985](https://github.com/go-gitea/gitea/security/advisories/GHSA-vpmc-c96f-hmx5): blocking a user who collaborated on more than 25 repositories of the same owner removed their access to only some of them.
- [CVE-2026-154282](https://github.com/go-gitea/gitea/security/advisories/GHSA-m6xx-969p-cqc7): the package registry accepted the token or password of a deactivated account.

Ten of the other fixes limit CPU or memory use in Markdown and commit rendering, the Actions views, and the npm, NuGet and Debian package endpoints. The release binaries are built with Go 1.27.5, which fixes six CVEs in the standard library.

The security releases [Forgejo 17.0.4](https://codeberg.org/forgejo/forgejo/src/branch/forgejo/release-notes-published/17.0.4.md) and [15.0.14](https://codeberg.org/forgejo/forgejo/src/branch/forgejo/release-notes-published/15.0.14.md) fix:

- A user who can create repositories could use a race condition and a path sanitisation bug during repository initialisation to write to arbitrary files on the host, which allows remote code execution. Forgejo now sandboxes writes to the temporary repository.
- An access token or authorised integration with `write:user` could add an SSH key to the user and gain access to all their repositories and APIs. `POST /user/keys` now requires username and password authentication.
- The `proc-receive` hook applied pushes to a wiki repository against the code repository, which made it possible to point another user's pull request at different commits.
- Quoted filenames bypassed the protected-file rules of branch protection.
- Commit status URLs accepted any URI scheme, including `javascript:`, and are now limited to HTTP and HTTPS.
- `go-chi/chi` and `golang.org/x/net` are updated to versions marked as security releases.

[GitLab 19.7](https://docs.gitlab.com/releases/19/gitlab-19-7-released/#post-quantum-ssh-keys) accepts `ssh-mldsa44-ed25519` SSH keys, which combine ML-DSA-44 with Ed25519, for pushing and pulling, signing commits, and as group SSH certificate authority keys. Generating one requires OpenSSH 10.6 or later. The release also lets users [update a GPG key in place](https://docs.gitlab.com/releases/19/gitlab-19-7-released/#update-gpg-keys-in-place) to extend its expiry or add a subkey. Verified commits keep their status, and commits signed with a revoked subkey are marked unverified.

According to [GitLab.com now supports post-quantum SSH keys](https://about.gitlab.com/blog/gitlabcom-now-supports-post-quantum-ssh/) (GitLab Blog), GitLab.com has an `ssh-mldsa44-ed25519` host key and supports `mlkem768x25519-sha256` key exchange, so the key exchange, host key and user key of a connection can all be post-quantum. The post includes the host key fingerprint and an `~/.ssh/config` block that lists the new algorithms first. GitLab rejects keys in the experimental `ssh-mldsa44-ed25519@openssh.com` format that OpenSSH 10.5 generates.

GitHub secret scanning [detects Confluent Cloud API secrets](https://blog.github.com/changelog/2026-12-22-secret-scanning-adds-a-detector-for-confluent/) and blocks pushes that contain them by default, including in free public repositories. For Enterprise Cloud customers, public monitoring [has alerts for generic secrets](https://blog.github.com/changelog/2026-12-22-public-monitoring-adds-alerts-for-generic-patterns/) such as private keys and database connection strings. Secret risk assessments [show how many publicly leaked secrets are attributed to the enterprise](https://blog.github.com/changelog/2026-12-17-secret-risk-assessments-show-enterprise-public-leaks/).

## Clients

[Git 2.98.0](https://github.com/git/git/releases/tag/v2.98.0) has 707 non-merge commits from 161 contributors, according to [Highlights from Git 2.98](https://blog.github.com/open-source/git/highlights-from-git-2-98/) (Elijah Newren, GitHub Blog). The maintainers numbered this release 2.98.0, up from 2.56.1, to show that Git 3.0 is close. After 2.99.0, the plan is for v3.0.0 and v2.99.1 to carry the same bug fixes, with 3.0.0 alone changing the defaults: SHA-256 object IDs and reftable for new repositories, and Rust required to build from source.

The new `transfer.connectivityCheck` setting, contributed by Kristofer Karlsson, selects an incremental connectivity check for fetches and pushes. It compares each incoming commit's top-level tree with its parents' trees and descends only into entries that differ, where the existing check reads the whole directory tree of the commits at the edge of the new history. GitHub runs it in `auto` mode and reports CPU spent on connectivity checks down 68% to 98% for eleven large monorepos. The default value, `full`, selects the existing check.

In repositories that share objects through alternates, object lookups again check the packfiles of every object directory before loose objects, which ran 1.89 times as fast in Patrick Steinhardt's benchmark. A `git fetch --depth 1` against a 7-million-object alternate, reported by Igor Wiedler at GitLab, spent 227 seconds checking connectivity and now finishes immediately. A push's connectivity check lists the repository's own refs once, where it had listed them a second time as alternate refs.

Other changes in 2.98.0:

- `git history squash` folds a range of commits into one and replays later commits on top.
- `git blame` reads `.git-blame-ignore-revs` from the root of the working tree automatically.
- `git status` prints a hint to run `git merge --continue` after a conflicted merge is resolved, a fix from Julia Evans, who also wrote the new `gitmergeconflicts` guide.
- Plain `git log --follow` returns to its pre-2.56 behaviour after a slowdown, and per-parent tracking is available as `--follow=merges`.
- Reflog expiry defaults, swapped by accident since 2.50, are back to 90 days for reachable commits and 30 for unreachable ones.
- `includeIf "hostname:<glob>"` loads configuration by machine hostname.
- `hook.<event>.enabled=false` now also disables scripts in the hooks directory.
- Reftable tables are synced to disk with their footer. A crash could previously publish a footerless table, after which Git read the repository as having no refs.

[delta 0.24.0](https://github.com/dandavison/delta/releases/tag/0.24.0) turns the experimental `delta tui` into a local code review tool. Comment threads attach to lines of a diff or to whole files, are stored in SQLite inside the git directory, and can sync with the review comments of a GitHub pull request. A coding agent reads and answers threads through `delta tui threads listen`.

The same release adds `delta cat` and `delta rgi`, an interactive search built on ripgrep and fzf. [0.25.0](https://github.com/dandavison/delta/releases/tag/0.25.0) marks changes between LF and CRLF line endings, and `delta` with no arguments opens the TUI.

[GitButler 0.23.6](https://github.com/gitbutlerapp/gitbutler/releases/tag/release%2F0.23.6) retries a fetch when another process, such as an agent, fetches the same repository at the same time. In the CLI, `--json` moves after the command and `--json-schema` prints the schema of a command's output. [0.23.7](https://github.com/gitbutlerapp/gitbutler/releases/tag/release%2F0.23.7) fixes several cases where `but pull` or Update lost a branch's earlier commits, including after a plain `git pull` on a checked-out `main` with linked worktrees.

In [Git prepares for its 3.0 release](https://lwn.net/SubscriberLink/1113183/274435b7696666a2/) on LWN, Daroc Alden covers the SHA-256 default planned for Git 3.0. Pushes and pulls work only between repositories that use the same hash, and the translation table that would convert between SHA-1 and SHA-256 is under discussion on the mailing list. Submodules complicate the transition, because a repository and its submodules have to be converted together.

Alden also covers `extensions.objectStorage`, part of Patrick Steinhardt's work on pluggable object stores, which in 2.98 has only the file-based backend. Building with `WITH_BREAKING_CHANGES=YesPlease` gives a Git with the 3.0 defaults.

## Forges

[GitLab 19.7](https://docs.gitlab.com/releases/19/gitlab-19-7-released/) adds Packhorse Edge in beta, a caching proxy for Git fetches that runs in a Kubernetes cluster in front of CI runners. It fetches each commit from the GitLab instance once and serves clones of allowlisted repositories from local disk. In GitLab's tests cached clones took about two seconds, down from 72, and 1,024 jobs cloned the same new commit at once and all succeeded. The cache covers shallow clones over HTTP(S), and fetches over SSH go directly to the GitLab instance.

Also in 19.7, the merge request list can be filtered by created or updated date, and any work items list can be viewed as a board with a column for each status. Fine-grained personal access tokens can read most of the GraphQL areas that previously returned null for them.

GitHub's pull request Overview page, in public preview, [can rerun a failed Actions job](https://blog.github.com/changelog/2026-12-17-pull-request-overview-page-improvements-public-preview/) from the Checks list and dismiss a review from its card. The edit history of the description is back, as is restoring a deleted branch from its Activity entry.

The [focused issue timeline preview](https://blog.github.com/changelog/2026-12-21-issue-timeline-preview-on-by-default-and-draft-issue-status/) is being turned on by default for all github.com users. It loads more comments and events up front, and moves project, milestone, sub-issue and issue type changes to an Activity panel. An opt-out is in the menu at the top of an issue's conversation.

GitHub's [notification email fixes](https://blog.github.com/changelog/2026-12-21-email-notification-fixes-on-github-com/) restore the `Cc:` and `X-GitHub-Recipient-Address` headers and apply the "Pull Request pushes" setting again. Labels, milestones and issue types with emoji or accented letters are now encoded in headers, which some mail servers had rejected. Addresses for repositories such as `.github` are quoted in the `To:` header, so filters that match the old address exactly may need updating.

In [A Quarter of All Broken GitHub Sponsors Money is Mine](https://excomdotdev.substack.com/p/a-quarter-of-all-broken-github-sponsors), Joe writes that a $5,000 one-time sponsorship for Nucleus was missing from the GitHub and Stripe dashboards when its 60-day hold ended. GitHub Support first replied on 17 December to a ticket opened on 24 November, and confirmed that Joe was affected by the bug [covered here last week](/2026/12/16/this-week-in-source-control.html) and would be paid on 22 December. From 11 December the dashboard showed the money plus $1,500, with GitHub as the sponsor.

Send links for next week to [@andrewnez@mastodon.social](https://mastodon.social/@andrewnez).
