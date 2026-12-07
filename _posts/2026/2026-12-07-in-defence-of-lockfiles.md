---
layout: post
title: "In Defence of Lockfiles"
date: 2026-12-07 18:00 +0000
description: "Reasons to commit a lockfile."
tags:
  - package-managers
  - dependencies
  - security
at_uri: "at://did:plc:q3moczhdry2263q35ffqqzs5/site.standard.document/3n43y5gjszu2x"
---

I got nerd sniped by Mike McQuaid last week and I've been thinking about it all weekend, mostly while walking the dogs. He [posted](https://mastodon.social/@mikemcquaid/117723252140972424):

> For the manyth time this year, upgrading your dependencies is a good idea.
>
> Maybe lockfiles were a bad idea.

I've written about lockfiles quite a few times over the past year: [Docker as the lockfile for system packages](/2025/12/18/docker-is-the-lockfile-for-system-packages.html), [whether lockfiles could just be SBOMs](/2025/12/23/could-lockfiles-just-be-sboms.html), [lockfile support for GitHub Actions](/2025/12/30/community-tools-bring-lockfile-support-to-github-actions.html), [lockfile format design](/2026/01/17/lockfile-format-design-and-tradeoffs.html), [a lockfile for import maps](/2026/01/19/importmap-lock.html) and [how lockfiles killed vendoring](/2026/02/10/lockfiles-killed-vendoring.html). I agree with Mike that everyone should be updating their dependencies regularly, but I think lockfiles are one of the best features language package managers have.

### Reasons

These are the things I think lockfiles help with:

- **Deploys**: Two servers deploying the same commit install the same versions, whether they run seconds apart with a release published in between or one is added by the autoscaler on Friday to a fleet deployed on Monday. I [wrote about a team](/2025/12/18/docker-is-the-lockfile-for-system-packages.html) whose servers ended up on different apt package versions depending on when each instance launched.
- **Speed**: Installs are faster, because the resolver has already run and the package manager only has to download the versions in the lockfile.
- **CI**: Every job in a CI matrix installs from the same file, so when a job fails only on Windows the platform is the one thing that differs from the jobs that passed.
- **Rollbacks**: A retried deploy installs what the failed one did, and reverting a bad commit restores the dependencies the previous commit was tested with.
- **Hotfixes**: A one-line hotfix to an application last deployed six months ago ships as a one-line change, on the same dependency versions as that deploy.
- **History**: `git log -p Gemfile.lock` gives the commit that added each version, and a reviewer sees every version change in the pull request diff. For queries beyond `git log`, I happen to have written [git-pkgs](https://github.com/git-pkgs/git-pkgs) for exploring that history.
- **Advisories**: When an advisory or a compromised release is announced, a search across lockfiles finds every affected repository, including the ones that only have it as a transitive dependency. Dependabot, SBOM generators and vulnerability scanners read the lockfile, and so do licence checkers.
- **Malware**: A malicious release from a compromised maintainer account is installed when a person or a bot next runs an update, and a [cooldown](/2026/03/04/package-managers-need-to-cool-down.html) adds a few days to that. A project that resolves on every build installs it on the next one, often with production credentials in the environment.
- **Tampering**: The checksums fail the install if a registry or mirror serves different bytes for a locked version.
- **Breakage**: When a new release of a dependency breaks something, it breaks in the pull request that updates the lockfile, where CI fails, instead of halfway through a deploy.

### Alternatives

There are other mechanisms that can stand in for a lockfile, but most of them have drawbacks or are missing something a lockfile has:

- A Docker image freezes the whole filesystem at build time, which is how [apt users](/2025/12/18/docker-is-the-lockfile-for-system-packages.html) and a lot of [JavaScript developers](/2025/12/19/why-javascript-needed-docker.html) got reproducible deploys.
- A compiled Go or Rust binary has its dependencies linked in at build time.
- Vendoring commits the dependency source to the repository.
- A distribution's stable release accepts only security patches and fixes for serious bugs, and a dated snapshot of a package index gives the resolver the same candidates every time.
- A virtualenv or `node_modules` directory on a long-lived server contains the versions from the last time someone ran install.

Homebrew, which Mike has maintained since 2009, is a rolling version of the distribution model: one current version of each formula, built into bottles and tested against its dependents in Homebrew's CI, so the maintainers do the resolution once for every user. A Docker image needs rebuilding and a compiled Go or Rust binary needs recompiling to get an update, and each is larger and harder to inspect than a lockfile, which is a list of versions and checksums that a reviewer can read in a diff and search with `grep`. An image built in March has March's OpenSSL in it until someone rebuilds, and someone has to run an image scanner to find that out.

A Docker image or a compiled binary is built for one platform, while a `Gemfile.lock` has a `PLATFORMS` section and a `uv.lock` is resolved for every operating system and architecture, so one file covers a Linux server and a Mac laptop. A snapshot of a package index makes a resolution repeatable, but every install has to compute it again, on a problem that is [NP-complete](/2026/02/06/dependency-resolution-methods.html) in the general case and with a resolver whose output can change between versions, while a lockfile stores the answer from the one time it was computed.

### Updates

There have been a lot more security releases this year, and with a lockfile each one is a pull request, a CI run and a deploy in every one of your repositories. Dependabot opens pull requests faster than maintainers merge them, and each merged update causes [lockfile conflicts](/2026/01/17/lockfile-format-design-and-tradeoffs.html) in the ones queued behind it. Updating a single package can also change the versions of other packages in the tree. Deleting the lockfile gets the fix to the next fresh install, and running servers and built images need a redeploy either way. I'd like to see the user experience of security updates in package manager tools improve.

Sometimes I want to resolve from scratch, like when testing a library against the latest versions of its dependencies. Even then I want a copy of the resulting lockfile, so I can reproduce a failing test the next morning.

I like lockfiles most because I decide when my dependencies change. Resolving on every install makes installing and updating the same operation, though I often want only one of them. I'd like updating my dependencies to be easier, but I don't want to give up being able to install them without updating them.
