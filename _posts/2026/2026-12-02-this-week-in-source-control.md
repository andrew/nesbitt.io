---
layout: post
title: "This Week in Source Control: 2 December 2026"
date: 2026-12-02 10:00 +0000
description: "Releases, advisories, and articles from across version control and forges"
tags:
  - git
  - weekly
  - twisc
---

This week's version control and forge news, gathered from release feeds for source control clients and forges, the [Lobsters vcs tag](https://lobste.rs/t/vcs), Hacker News, and my boosts on [Mastodon](https://mastodon.social/@andrewnez). Package management news is in the Saturday [This Week in Package Management](/2026/11/28/this-week-in-package-management.html) roundup.

## Releases

[delta 0.23.0](https://github.com/dandavison/delta/releases/tag/0.23.0) shows merge conflicts in the TUI and prints the blank lines between hunks. Under difftastic, a changed line appears once when the screen is too narrow for side-by-side view. The release fixes crashes and wrong-file staging and discarding for files with unusual names, and includes a [pull request](https://github.com/dandavison/delta/pull/2369) that adds publishing to PyPI.

[GitHub Desktop 3.7.1](https://github.com/desktop/desktop/releases/tag/release-3.7.1) improves protection against revoked certificate authorities and updates Electron to v44.11.2. Commit-range and branch-comparison diffs now use Git's built-in diff even when a `diff.external` tool is configured.

[3.7.0](https://github.com/desktop/desktop/releases/tag/release-3.7.0), whose multiple-account support was [covered last week](/2026/11/25/this-week-in-source-control.html), also added an option to push automatically after a commit. Operations on selected files now match those filenames literally when a name contains wildcard or Git pathspec syntax.

## Elsewhere

[BugStage](https://bugstage.dev) is a self-hosted Git web server and discussion board for open source projects with a single maintainer, from the author of PocketBase. Contributions go through discussions in place of pull requests: contributors paste code into a thread or upload a patch file made with `git diff`.

Guests and regular users get read-only Git access over HTTPS, and the maintainer alone can write, over SSH. Users can subscribe to project events such as new releases and security fixes. There is no built-in CI, and build and release flows are scripted through PocketBase's server-side hooks and Web APIs.

Git operations run through [go-git](https://github.com/go-git/go-git), and the author reports that a full clone of PocketBase, with more than 2,500 commits and 290 tags, takes around 5 minutes, or about 3 seconds with `--depth=1`. The author runs an instance at [ganigeorgiev.com](https://ganigeorgiev.com) and [moved PocketBase's repository](https://github.com/pocketbase/pocketbase/issues/7872) to it on 26 October, with no GitHub mirror.

SAP [told dpa](https://www.faz.net/agenturmeldungen/dpa/sap-haben-verdaechtige-aktivitaeten-identifiziert-201721612.html) (article in German) on 26 November that it had identified suspicious activities and taken measures to protect customers. According to an internal notice that dpa saw in part, the activity was found within GitHub, described there as SAP's platform for developer productivity and software delivery, and employees were told to check whether they need to change credentials.

SAP said it has found no sign of unauthorised access to customers' business data. Der Spiegel had reported the incident as a hacker attack, which SAP did not confirm.

[jjack](https://github.com/david-crespo/jjack) (David Crespo) is a CLI and TypeScript library for managing stacks of GitHub pull requests from jj. It began as a port of the `native-stacks` branch of jj-spr. When a change lower in a stack is edited, jjack adds a commit to that pull request's branch and merge commits to the branches above it, so every branch is updated with an ordinary push and reviewers see the update as new commits.

Pull requests can be listed in a JSON stack file, where one entry can cover several changes, and jjack registers them as a native GitHub stack. A [comparison document](https://github.com/david-crespo/jjack/blob/main/docs/comparison.md) covers jj-spr, jj-ryu and jj-stack. Crespo writes in the README that the code was written entirely by LLMs and is unread by its author, and recommends one of those three to people looking for a stack tool.

In [Source Control From Hell](https://frantic.im/git/), Alex Kotliarskyi describes the process at a first job building a Delphi help desk application. Developers uploaded changes to a shared folder on a Windows server and described them by hand in a ticket, and the tech lead copied them into an integration folder. Anyone about to upload announced it aloud to the room.

Kotliarskyi wrote a FAR Manager plugin that locked the folder, then found Git in 2009 and proposed it to the tech lead, who turned it down.

GitHub secret scanning's `slack_incoming_webhook_url` detector [now matches only](https://github.blog/changelog/2026-11-23-secret-scanning-reduces-false-positives-for-slack) URLs in Slack's incoming-webhook format.

Send links for next week to [@andrewnez@mastodon.social](https://mastodon.social/@andrewnez).
