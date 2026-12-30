---
layout: post
title: "This Week in Source Control: 30 December 2026"
date: 2026-12-30 10:00 +0000
description: "Releases, advisories, and articles from across version control and forges"
tags:
  - git
  - weekly
  - twisc
---

This week's version control and forge news, gathered from release feeds for source control clients and forges, the [Lobsters vcs tag](https://lobste.rs/t/vcs), Hacker News, and my boosts on [Mastodon](https://mastodon.social/@andrewnez). Package management news is in the Saturday [This Week in Package Management](/2026/12/26/this-week-in-package-management.html) roundup.

## Security

[git-credential-oauth 0.18.1](https://github.com/hickford/git-credential-oauth/releases/tag/v0.18.1) fixes [GHSA-vcv3-8jrf-g6v3](https://github.com/hickford/git-credential-oauth/security/advisories/GHSA-vcv3-8jrf-g6v3), rated high and reported by Haobo Huang and Rongen Wang of NitroHex Security. A malicious Git server that a user cloned from or connected to could return an OAuth token containing a line break. The extra lines were injected into the Git credential protocol and gave the server credentials for another host, such as github.com. The helper now refuses line breaks and NUL in its output and requires HTTPS for its built-in public hosts.

To get users' attention, the maintainer [rotated the helper's OAuth client secret on github.com](https://github.com/hickford/git-credential-oauth/issues/133). [0.18.2](https://github.com/hickford/git-credential-oauth/releases/tag/v0.18.2) has the new secret, and GitHub rejects versions with the old one with an `incorrect_client_credentials` error. The advisory has a workaround for anyone who has to wait: configure the helper only for named hosts.

[git-credential-oauth 0.19.0](https://github.com/hickford/git-credential-oauth/releases/tag/v0.19.0) adds the OAuth device flow for Gitea, for signing in from a headless machine. Gitea's OAuth2 provider [supports the flow](https://github.com/go-gitea/gitea/pull/36960) from 29.0.0. The helper now requests the `read:repository` and `write:repository` scopes from Gitea, and configures Gitea and Forgejo hosts separately.

In the TUI of [delta 0.26.1](https://github.com/dandavison/delta/releases/tag/0.26.1), a command or `visit-command` with a placeholder inside its own quotes is refused, because a file or branch name could otherwise run as a command. The new search pipelines run only when every command and option in them is one that delta lists as read-only, and an edited command that would write files is refused.

[Forgejo 17.0.5](https://codeberg.org/forgejo/forgejo/src/branch/forgejo/release-notes-published/17.0.5.md) and [15.0.15](https://codeberg.org/forgejo/forgejo/src/branch/forgejo/release-notes-published/15.0.15.md) are security releases, and Forgejo's maintainers [say](https://floss.social/@forgejo/117837826010191244) Forgejo Actions can be enabled again once they are deployed, reversing the advice to disable it in [last week's roundup](/2026/12/23/this-week-in-source-control.html). The fixes:

- Pull request creation accepted git references other than branches as the base. An attacker could use this to run their own workflow on a `pull_request_target` event with access to repository secrets. The base now has to be a named branch in the base repository.
- A second way to exploit repository initialisation, through writes inside the temporary directory, was found after the fix in 17.0.4 and 15.0.14. Writes during initialisation now go through a check for unexpected symlinks.
- Anonymous issue search returned issues from public repositories with private owners on instances using the bleve, Elasticsearch or Meilisearch indexers. The previous release fixed only the database indexer. Administrators using those indexers need to rebuild the issue index.
- With a trusted SSH certificate authority configured, a public key signed as a principal could give SSH access to another user's account, because lookups of principals also matched user and deploy keys.

[Radicle 1.11.0](https://radicle.dev/2026/12/23/radicle-1.11.0.html) fixes flaws in how collaborative objects (COBs) were signed. COBs store Radicle's issues, patches and repository identities. The team found the flaws in an audit that followed the [network protocol vulnerabilities](https://radicle.dev/2026/09/23/disclosure-of-vulnerability-in-network-protocol) disclosed in September, and reports finding no exploits of them on the public network. Among the fixes:

- Anyone could republish a change signed by another user, on the same or a different COB, for example to close an issue again after it had been reopened. New actions include a second signature that covers their position in the history.
- Any user could act as a delegate on issues and patches by citing a forged identity document. Only accepted revisions of the repository identity now count.
- Cloning or fetching could fall back to an older repository identity and restore the rights of a removed delegate.
- A peer could crash a node with an oversized message, invalid timestamps or a very long COB history.

Radicle 1.11.0 also requires Git 2.47 and OpenSSH 9.5, adds `rad patch edit --target` to change the branch a patch merges into, and shows in `rad patch show` whether a patch conflicts with its target. The team is preparing Radicle 2.0.0-alpha.1, which will address the network protocol vulnerabilities and connect nodes through iroh.

[GHSA-6pgr-frw3-h28m](https://github.com/go-gitea/gitea/security/advisories/GHSA-6pgr-frw3-h28m), rated medium, is a race in Gitea's new merge queue that was fixed before the feature reached a release. The queue pushed a merge group to the protected branch by ref name, where CI had tested a specific commit. A collaborator with write access could overwrite the group branch just after the queue built it and get an unreviewed commit merged when a repository admin was the last to enqueue.

[Gitea 29.0.0](https://blog.gitea.com/release-of-29.0.0/) contains more than 150 security fixes, and the Gitea team plans to add details to the release post in about two weeks. Its changes to authentication, keys and tokens:

- Requests that pass a token in the `token` or `access_token` query parameter [are treated as anonymous by default](https://github.com/go-gitea/gitea/pull/40297), because tokens in URLs end up in proxy and access logs.
- An access token that an app creates with an OAuth2 token [expires with that token](https://github.com/go-gitea/gitea/pull/41223), by default after an hour at most. Access tokens, deploy keys and deploy tokens [can be given an expiry date](https://github.com/go-gitea/gitea/pull/41122).
- DSA SSH keys [are rejected](https://github.com/go-gitea/gitea/pull/40332), and the built-in SSH server offers SHA-1 algorithms only when configured to.
- Hybrid `ssh-mldsa44-ed25519` keys [are supported](https://github.com/go-gitea/gitea/pull/40660) for users and as a host key, and passkeys can use ML-DSA.
- Commits signed with X.509 certificates [can be verified](https://github.com/go-gitea/gitea/pull/40750) against a configured list of certificate authorities.
- Allow and deny rules in a new `[egress]` section [control outgoing requests](https://github.com/go-gitea/gitea/pull/41079) for webhooks, migrations, mirrors and OAuth2 avatars, including requests sent through a proxy.
- OpenID 2.0 sign-in [is removed](https://github.com/go-gitea/gitea/pull/40231), and pushes that bypass Gitea's SSH and HTTP interfaces [are always rejected](https://github.com/go-gitea/gitea/pull/41068).

GitHub secret scanning [detects Anthropic OAuth tokens and client secrets, Baseten API keys and LogicMonitor SCIM tokens](https://blog.github.com/changelog/2026-12-26-secret-scanning-adds-anthropic-and-baseten-detectors/), and push protection blocks the Anthropic ones by default. It also [detects CrowdStrike CIDs and Falcon tokens and GoDaddy personal access tokens](https://blog.github.com/changelog/2026-12-23-secret-scanning-adds-crowdstrike-and-godaddy-detectors/). The same update adds Buildkite, Cloudflare, Docker, Firebase, Flickr, GitLab and Siemens secrets to the push protection defaults.

## Clients

[lazygit 0.69.0](https://github.com/jesseduffield/lazygit/releases/tag/v0.69.0) renders diffs with a built-in renderer similar to delta, without syntax highlighting or side-by-side view. The files panel shows staged and unstaged changes in two sections. The whole-graph view has been repaired and by default shows local branches and their upstreams, with `e` toggling individual branches and tags, and branch logs use lazygit's own commit graph. Blame works on the "ours" and "theirs" hunks of a merge conflict, and repositories in the reftable format are supported.

[delta 0.26.1](https://github.com/dandavison/delta/releases/tag/0.26.1) adds code search (`,`) and file finding (`.`) to its experimental TUI. Both are "pipeline apps": an editable shell pipeline such as `rg foo | sort | head -n 20`, a list of its output that updates as the pipeline is edited, and a preview of the selected item. They replace `delta rgi`, added two releases ago and now removed. Outside the TUI, delta supports reftable and SHA-256 repositories.

[GitButler 0.23.8](https://github.com/gitbutlerapp/gitbutler/releases/tag/release%2F0.23.8) limits automatic fetches to the remotes a project uses, and adds `but clone`, `but log` and `but revert` to the CLI. It fixes two bugs that deleted files: one when a folder was committed in place of a file that another branch changed, and one that removed untracked files when editing a commit with `status.showUntrackedFiles` set to `no`. In the experimental native app, "Merge stack" merges a whole stack at once when it uses GitHub's stacked pull requests.

Also out: [delta 0.26.3](https://github.com/dandavison/delta/releases/tag/0.26.3)

Stefan Sperling [imported Game of Trees into the OpenBSD base system](https://mail-archive.com/source-changes@openbsd.org/msg166867.html) on 27 December, as [reported](https://www.undeadly.org/cgi?action=article;sid=20261227194742) by Peter N. M. Hansteen in the OpenBSD Journal. Changes to Game of Trees are now committed to OpenBSD's CVS first and synced to the got.git repository, which is still where releases are made and where got-portable gets its updates. The `devel/got` port is removed, and the UIDs and GIDs of the `_gotd`, `_gotwebd` and `_gotsysd` accounts change, so existing installations need adjusting.

[Beyond the Git bottleneck: scaling Git on any server](https://www.source.dev/journal/beyond-the-git-bottleneck) (Source.dev) describes how SourceFS, the company's virtual filesystem, reduces the load of checkouts on an unmodified Git server. A checkout requests a shallow, partial clone containing only commits and trees. Files already in the SourceFS backend appear as virtual files, and their content is downloaded on first `open()`.

SourceFS also caches raw commit objects, so a later checkout of the same commit is served from that cache in place of a packfile from the Git server. Trees are rebuilt locally, and the rebuilt root hash is compared with the one in the commit. For the Android Open Source Project, Source.dev reports checkouts 26 times faster and local disk use down from 120 GB to 307 MB.

In [Adventures in hipsterland: trying out JJ](https://rmpr.xyz/Adventures-in-hipsterland-trying-out-JJ/), Paul Mairo explains going back to git after trying Jujutsu. Mairo keeps all work as commits on a local `master` rebased onto `origin/master`, and includes a script that uses `git replay` to turn a range of those commits into a pull request. Mairo's reasons for returning:

- An LLM resolves conflicts as they come up, so there is less reason to defer them.
- jj snapshots the working copy before most commands, and undoing several of them takes more steps than `git reset --hard`.
- GitHub only accepts git, which jj reaches through its git backend.
- jj has no equivalent of Magit, which Mairo also uses for GitHub pull requests.

[Tips for git e-mail patch workflows in meli](https://meli-email.org/posts/2026-12-28-Patch-workflow.html) (meli) covers reviewing mailing list patches in the meli terminal mail client. A patch can be applied from the message view with `pipe-attachment 0 git am -3`, and `pager.filter` can pass mail through `bat` for diff highlighting. `listing.highlight_self` flags list mail addressed to the user, and `public-inbox import-thread` fetches a whole thread from lore.kernel.org.

## Forges

[Gitea 29.0.0](https://blog.gitea.com/release-of-29.0.0/) adds a merge queue for protected branches, which tests each queued pull request together with the ones ahead of it and merges it when the required checks pass. Review comments can span several lines and include code suggestions that anyone with push access can apply as a commit. Releases can be made immutable, and new release assets show a SHA-256 digest. Wikis support directories. Migrations and mirrors accept SSH addresses, and repositories can be migrated from Bitbucket.

Gitea 29 requires Git 2.43 or newer and disables Git's automatic maintenance, which could stall pushes, repacking repositories from an hourly `repo_maintenance` task. The go-git backend, Git's dumb HTTP protocol, the unfinished federation feature and migration from local paths are removed. Cloning a repository now requires its Code unit to be enabled, and `pull_request` workflows run on a test merge of the pull request into its target branch.

Also out: [forges 0.4.3](https://github.com/made-in-common/forges/releases/tag/v0.4.3)

[deployhut](https://deployhut.site/) provides builds.sr.ht manifests that publish a static site to sourcehut pages on every push, for plain HTML and ten generators including Hugo, Jekyll, Zola and mdBook. The manifests get pages access through `oauth: pages.sr.ht/PAGES:RW`, which replaces a manually created token or secret. The source is on sourcehut and patches go to its mailing list.

[Re-architecting GitHub's DNS](https://blog.github.com/engineering/architecture-optimization/re-architecting-githubs-dns-building-a-simpler-more-resilient-stack/) (Fabian Aguilar Gomez, GitHub Blog) describes Excelsior, GitHub's new internal DNS stack. PowerDNS Recursor and Authoritative Server replace a chain of Unbound, NSD and a hidden PowerDNS primary. Each host serves queries from a local LMDB database that Lightning Stream replicates through Azure Blob Storage, using an Azure backend GitHub contributed to PowerDNS's Simpleblob library. The team shadowed production queries to the new stack with dnstap before cutover.

In [Publishing Git repos with a static site generator](https://alexwlchan.net/2026/static-git/), Alex Chan describes moving personal code off GitHub to bare repositories on a local drive. A script reads them with pygit2 and renders each public project as static pages with a commit list, diffs and a file tree. Caddy serves the `.git` directory too, so clones work over Git's dumb HTTP protocol. A `post-receive` hook runs each project's test script in place of GitHub Actions, and contributions come as patches by email.

In [I'm Leaving GitHub, Personally](https://matthewsanabria.com/posts/leaving-github-personally/), Matthew Sanabria writes about moving personal projects to Tangled from 1 January. Sanabria cites GitHub's availability in 2026 and how many services go down together in an outage. Sanabria's complaints about code review are that large diffs are slow, a force-push breaks existing review comments, and comments can only be placed on changed lines. Sanabria also finds issue tracking too tied to repositories, with metadata split across organisations and projects as well as repositories.

Send links for next week to [@andrewnez@mastodon.social](https://mastodon.social/@andrewnez).
