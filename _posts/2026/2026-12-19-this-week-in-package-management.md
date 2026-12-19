---
layout: post
title: "This Week in Package Management: 19 December 2026"
date: 2026-12-19 10:00 +0000
description: "Releases, advisories, and articles from across the package management world"
tags:
  - package-managers
  - weekly
  - twipm
---

This week's package management news, gathered from the [package manager OPML feed collection](https://github.com/ecosyste-ms/package-managers-opml), my posts and boosts on [Mastodon](https://mastodon.social/@andrewnez), and anything people sent me. Version control and forge news is in the Wednesday [This Week in Source Control](/2026/12/16/this-week-in-source-control.html) roundup.

## Security

npm [is targeting 28 February 2027 to end direct publishing with bypass-2FA granular access tokens](https://blog.github.com/changelog/2026-12-14-npm-ending-bypass-2fa-direct-publishing-feb-28-2027-whats-next-ga/), when every such token with direct-publishing access will expire. CI workflows that publish directly can move to trusted publishing. A new bypass-2FA token can still be used for staged publishing, where a maintainer approves each release with 2FA.

GitHub's package firewall [now checks Python packages pulled from PyPI](https://blog.github.com/changelog/2026-12-14-package-firewall-now-supports-pypi-packages/) against an enterprise's policy, as it already did for npm. For a Python package manager pointed at it, the firewall endpoint blocks packages with malware advisories, vulnerabilities above a chosen severity, a publish date inside a minimum package age, or an attestation downgrade. The support is in public preview on GitHub Enterprise Cloud.

[OpenTofu 1.13.12](https://github.com/opentofu/opentofu/releases/tag/v1.13.12) and [1.12.14](https://github.com/opentofu/opentofu/releases/tag/v1.12.14) fix [GHSA-6v8p-grxf-g7q5](https://github.com/opentofu/opentofu/security/advisories/GHSA-6v8p-grxf-g7q5), rated Medium. A module fetched during `tofu init` could call `file` or a related function in the source address of a child module, and OpenTofu then sent the contents of a file from anywhere on disk to the server named in that address. In the fixed releases, those expressions in a module from a remote package can read only files from the same package.

GitHub Apps [can now accept an Actions workflow's OIDC token](https://blog.github.com/changelog/2026-12-18-github-apps-now-trust-actions-workflows-as-credentials/) in place of a stored private key. An organisation owner creates a workload federation policy that lists one repository, workflow file, branch and set of event types, and a matching run exchanges its token for a short-lived installation access token through `actions/create-github-app-token` 3.5.0 or later. The public preview covers private apps that are installable only on their owning organisation.

## Releases

[Bun 1.5](https://bun.com/blog/bun-v1.5) adds an ahead-of-time compiler, a type checker, a linter and a formatter. The release has security fixes for `bun install`, `bunx`, `bun publish` and `bun pm pack`, and Bun now reads package tarballs more like npm does and rejects some malformed ones that it previously installed. `bun build --library` builds a package for publishing and writes a `package.json` with its `exports`, `types` and `files` fields set.

[pnpm 12.30.0 to 12.30.1](https://pnpm.io/blog/releases/12.30.1) can install an npm package from `devDependencies` as a tool. pnpm links only the tool's commands into `node_modules/.bin`, so the project's code cannot import it, and hoists none of its dependencies. A config dependency, a package pnpm installs before resolution to supply shared settings, can now distribute patches for other dependencies. A patch can list the GHSA advisories it fixes, and `pnpm audit` suppresses those once the lockfile records the patch.

[pnpm 13.0.0-alpha.0](https://github.com/pnpm/pnpm/releases/tag/v13.0.0-alpha.0), the first pnpm 13 prerelease, installs from the global virtual store by default and writes `pnpm-lock.yaml` in a new `v13` format. A project gets a peer dependency only from its own dependencies or the workspace root's, where previously another workspace project could supply it. pnpm also caches dependency builds that change no files in their package, so later installs on the same machine reuse the package without running its scripts.

[mise 2026.12.7 to 2026.12.12](https://github.com/jdx/mise/releases/tag/v2026.12.12) adds [`mise sbom`](https://github.com/jdx/mise/pull/16833), which prints a CycloneDX 1.6 SBOM of a project's tools with the download URL and checksum for every platform in `mise.lock`. The experimental [`mise deps upgrade`](https://github.com/jdx/mise/pull/16921) refreshes a project's Cargo, npm, uv, Bundler and Go lockfiles, GitHub Actions pins and Docker image digests, and `--minimum-release-age` limits upgrades to releases older than the given age. With [`verify_installs`](https://github.com/jdx/mise/pull/16974), `mise.lock` records a digest of each tool's unpacked files and `mise install` reinstalls a tool whose files have changed.

[Conda 26.11.0](https://github.com/conda/conda/releases/tag/26.11.0) adds `conda plugins install`, `remove` and `update` subcommands that validate plugin packages before installing or updating them. Channel credentials are no longer written to `repodata_record.json` entries in the package cache.

[Renovate 45.29.0 to 45.43.4](https://github.com/renovatebot/renovate/releases/tag/45.43.4) [exempts security updates from npm's minimum release age](https://github.com/renovatebot/renovate/pull/48763) when `minimumReleaseAgeExcludeSecurityUpdates` is set. Renovate passes `--min-release-age-exclude` for those packages while it updates the lock file, so npm 11.17.0 or later installs the fixed version despite a `min-release-age` in `.npmrc`. Updating the Maven Wrapper runs `./mvnw` from the repository checkout, which can execute arbitrary code, and self-hosted administrators [now have to opt in to it](https://github.com/renovatebot/renovate/pull/48854).

[DNF5 5.4.10.0](https://github.com/rpm-software-management/dnf5/releases/tag/5.4.10.0) requires authorisation in `dnf5daemon-server` for staging offline transactions. `dnf5 clean` stops at symlinks in the repository cache, and the copr plugin validates repository ids.

[DNF 4.25.0](https://github.com/rpm-software-management/dnf/releases/tag/4.25.0) fixes the GPG signature check overwriting its result for untrusted keys, and ignores untrusted signatures on a package when a trusted one is present. `dnf-automatic` takes a systemd inhibitor lock while it runs.

[uv 0.13.15 to 0.14.0](https://github.com/astral-sh/uv/releases/tag/0.14.0) [stores one copy of a wheel by its contents](https://github.com/astral-sh/uv/pull/23819) in a content-addressed cache, where it previously kept a copy per index, and rejects wheels with two entries for the same output path. The file size an index returns, or the one recorded in `uv.lock`, is now an upper limit on a download. Without that limit an index can stall uv by sending data indefinitely. On macOS and Windows uv uses the system certificate store by default.

[ORAS 1.5.0](https://github.com/oras-project/oras/releases/tag/v1.5.0) sends credentials given on the command line only to the target registry, and reads the credential store for any other host, such as a redirect or a cross-host upload location. The experimental `oras check` reads an artifact's manifest, config and layers and checks each against its digest and size.

[rustup 1.29.4](https://blog.rust-lang.org/2026/12/17/Rustup-1.29.4/) updates rustls and OpenSSL so that rustup uses post-quantum key exchange whenever possible.

[Homebrew 7.0.21](https://github.com/Homebrew/brew/releases/tag/7.0.21) includes changes that I wrote to make `brew bundle` [reuse Go module version lookups](https://github.com/Homebrew/brew/pull/24929) and [check Cargo packages without downloading crates](https://github.com/Homebrew/brew/pull/24930).

[Dependabot Core 0.409.0](https://github.com/dependabot/dependabot-core/releases/tag/v0.409.0) [uses the registry's publish time](https://github.com/dependabot/dependabot-core/pull/16955) for Cargo cooldowns.

Also out:

- [pipx 1.21.8](https://github.com/pypa/pipx/releases/tag/1.21.8)
- [sbt 2.1.3](https://github.com/sbt/sbt/releases/tag/v2.1.3)
- [Nix 2.36.1](https://github.com/NixOS/nix/releases/tag/2.36.1)
- [NuGet Client 8.3.0.15](https://github.com/NuGet/NuGet.Client/releases/tag/8.3.0.15)
- [diffoscope 342](https://diffoscope.org/news/diffoscope-342-released/)
- [vlt 1.10.1](https://github.com/vltpkg/vltpkg/releases/tag/v1.10.1)
- [Spack 1.2.3](https://github.com/spack/spack/releases/tag/v1.2.3), [1.1.2](https://github.com/spack/spack/releases/tag/v1.1.2) and [1.0.5](https://github.com/spack/spack/releases/tag/v1.0.5)
- [PSResourceGet 1.2.2](https://github.com/PowerShell/PSResourceGet/releases/tag/v1.2.2)
- [Go 1.28rc1](https://github.com/golang/go/releases/tag/go1.28rc1)
- [Alpine 3.25.1](https://alpinelinux.org/posts/alpine-3.25.1-released/)

## Articles

[Go Contributions in the LLM Era](https://go.dev/blog/llm-era) (The Go team, Go Blog) reports that change lists sent to the Go project over the past three months are more than double the number from the same period last year. Casual contributions have tripled and the share that lands has halved to 30%.

The Go team's new policy requires contributors to have reviewed their own contribution and to be able to explain every changed line. AI tools must not be listed as co-authors, and bug reports and fixes must state their impact. Maintainers may close a contribution that misses these requirements before reviewing it.

In [How coverage.py is going](https://nedbatchelder.com/blog/202612/how_coveragepy_is_going), Ned Batchelder writes that he worked through AI-generated issues and pull requests from late October through November, making seven releases with 40 changes that closed 32 issues. An Anthropic service that analyses projects for security problems has reported 30 "security" bugs and 49 "ordinary" ones in coverage.py, of which Batchelder counts one or two as possibly viable security issues. One of his monthly funding sources is also ending.

[Poor man's dynamic derivations](https://fzakaria.com/2026/12/12/poor-mans-dynamic-derivations) (Farid Zakaria) looks for a way to make a Nix build graph depend on the output of a program while the dynamic derivations feature is still experimental. `builtins.exec` runs a program during evaluation, but its output can differ between runs. Zakaria runs the program inside Rewind, a deterministic VM in which the clock, randomness and thread schedule are pinned inputs.

In a second post, [QEMU is wasting your time](https://fzakaria.com/2026/12/11/qemu-is-wasting-your-time), Zakaria runs NixOS tests in Rewind, whose virtual clock jumps to the next timer when the guest is idle. A test with a 90 second sleep finished in about two seconds of wall time.

[The Flowers Volunteers Model Of FOSS](https://www.softwaremaxims.com/blog/foss-model-volunteers) (Thomas Depierre) models open source maintainers as local volunteers, like the people who tend a council's flower beds or judge at gaming events: niche experts with the time, skills and drive to share what they know. Depierre concludes that paying them will have little effect on how many there are, and that funders should pay for shared tooling, since a better build system paid for once benefits all the maintainers who use it.

The PHP Foundation's Ecosystem Security Team, funded by Alpha-Omega, [has a new lead and two new members](https://thephp.foundation/blog/2026/12/15/the-next-step-of-the-ecosystem-security-team/). Alexandre Daubois writes that security reports to php-src are now triaged by Tamis, an automated harness that flags duplicates and prepares each report for a human reviewer. For the next six months the team plans to add widely used libraries to its work on the PHP runtime.

In [Highly available Private Packagist Self-Hosted on Kubernetes](https://blog.packagist.com/highly-available-private-packagist-self-hosted-on-kubernetes/), the Private Packagist team powers off a node while three `composer install` loops run against a three-node cluster. With three repository replicas all 479 runs succeeded, because Composer retries a failed GET up to three times and the retries reached the other pods. On a single replica, 25 of 363 runs failed and the repository was unreachable for six minutes.

## Papers

[Independent Rebuilding of Rust Crates: An Empirical Study](https://arxiv.org/abs/2612.21103) (Chenye Ni et al., arXiv) rebuilds 20,000 crates.io releases with OSS-Rebuild and reproduces 10.3% byte for byte. 68.6% of runs stop before comparison, mostly while locating the source, determining the toolchain or preparing the dependency index. Of the 4,229 releases whose bytes differ, 1,717 differ only in archive properties such as timestamps or in the recorded commit identifier. The most common cause among the rest is the Cargo version.

[Are Good First Issues Still Good for OSS Newcomers in the GenAI Era?](https://arxiv.org/abs/2612.19582) (Shunzi Yang et al., arXiv) compares 437 GitHub repositories before and after generative AI tools. The monthly supply of newly labelled good first issues per repository fell 37.0% while newcomer participation rose. Newcomers' first pull requests on those issues went from a 4.35 percentage point acceptance advantage over other pull requests to a 1.24 point deficit.

[Beyond a Bill: Tracing, Mining and Assessing Packages in the Debian Ecosystem](https://arxiv.org/abs/2612.24057) (Nicole Hoess et al., arXiv) traces packages across three Debian releases to their packaging and upstream repositories, and annotates their SBOM dependency graphs with maintenance and quality indicators. Code size and complexity are associated with severe vulnerabilities, while activity and developer metrics are not. A score combining the indicators performs about as well as a simple rule based on vulnerability history and package size.

## Elsewhere

Dependabot version updates [can be triggered through the REST API](https://blog.github.com/changelog/2026-12-15-trigger-version-updates-from-the-dependabot-api-ga/), for one `dependabot.yml` entry or for a multi-ecosystem group. A second endpoint returns each job's status and the pull requests it opened.

From February 2027 PostgreSQL [will ship minor releases every two months](https://www.postgresql.org/about/news/changes-to-the-postgresql-minor-release-schedule-3482/), on the second Thursday of even-numbered months. The project has fixed more security vulnerabilities in the past six months than in the ten years before, and the new schedule shortens the time between a fix and its release.

The crates.io API [will return a crate's versions, keywords and categories only on request](https://blog.rust-lang.org/2026/12/18/crates-io-api-crate-versions/) from 1 February 2027, and the versions endpoint will paginate every response, ten to a page by default. `GET /api/v1/crates/{name}` receives roughly 62 million requests a week and some of its responses are several megabytes. Cargo uses the sparse index, which has every version of a crate in one file with no rate limits, and the crates.io team recommends it to other clients.

FOSDEM 2027 has [a PHP devroom for the first time since 2019](https://thephp.foundation/blog/2026/12/11/php-devroom-at-fosdem-2027/), on the morning of Sunday 31 January, with a schedule of talks on open source security.

## git-pkgs

I tagged 6 repos this week:

- [bibtex v0.1.1](https://github.com/git-pkgs/bibtex/releases/tag/v0.1.1)
- [clone v0.8.0](https://github.com/git-pkgs/clone/releases/tag/v0.8.0)
- [manifests v0.16.0](https://github.com/git-pkgs/manifests/releases/tag/v0.16.0)
- [pom v0.1.10](https://github.com/git-pkgs/pom/releases/tag/v0.1.10)
- [proxy v0.13.0](https://github.com/git-pkgs/proxy/releases/tag/v0.13.0)
- [registries v0.16.0](https://github.com/git-pkgs/registries/releases/tag/v0.16.0)

Send links for next week to [@andrewnez@mastodon.social](https://mastodon.social/@andrewnez).
