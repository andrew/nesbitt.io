---
layout: post
title: "This Week in Package Management: 5 December 2026"
date: 2026-12-05 10:00 +0000
description: "Releases, advisories, and articles from across the package management world"
tags:
  - package-managers
  - weekly
  - twipm
---

This week's package management news, gathered from the [package manager OPML feed collection](https://github.com/ecosyste-ms/package-managers-opml), my posts and boosts on [Mastodon](https://mastodon.social/@andrewnez), and anything people sent me. Version control and forge news is in the Wednesday [This Week in Source Control](/2026/12/02/this-week-in-source-control.html) roundup.

## Security

[mise 2026.11.15 to 2026.12.0](https://github.com/jdx/mise/releases/tag/v2026.12.0) [removes the `ubi:` backend](https://github.com/jdx/mise/releases/tag/v2026.11.15) for security reasons, and a config that still names it fails to install with a pointer to `github:` or `gitlab:`. Installs from `github:`, `gitlab:` and `forgejo:` now require a checksum list that names the asset. 2026.12.0 removes the deprecated `env.mise.*` and `shorthands_file` config forms, so a config that uses them fails to parse.

[OpenTofu 1.13.11](https://github.com/opentofu/opentofu/releases/tag/v1.13.11) and [1.12.13](https://github.com/opentofu/opentofu/releases/tag/v1.12.13) fix SSH connections for provisioners, which checked a bastion host against `host_key` when `bastion_host_key` was the setting meant for it. If a configuration used `host_key` for the bastion, set `bastion_host_key` to the same value. Provider metadata downloads from a network mirror are now bounded by the `Content-Length` header.

## Releases

[pnpm 12.25.0 to 12.25.1](https://pnpm.io/blog/releases/12.25.1) [builds and runs Rust crates](https://pnpm.io/blog/releases/12.25.0). `pnpm add -g crate:ripgrep@14` builds a crate's executables and links them into the global bin directory, and `pnx crate:<name>` runs one with a Rust toolchain kept in the pnpm store. `pnpm pack` now accepts a package spec, as `npm pack <spec>` does.

pnpm also rejects a tarball, git or directory dependency whose `package.json` has an invalid name. A name such as `esbuild@0.20.0(` could be read as a registry package entry in the lockfile and in `allowBuilds`.

The Maven team expects [Maven 4.0.0-rc-7](https://github.com/apache/maven/releases/tag/maven-4.0.0-rc-7) to be the last release candidate before 4.0.0 GA.

[Harbor 2.16.0](https://github.com/goharbor/harbor/releases/tag/v2.16.0) replaces Redis with Valkey as the cache backend and ships arm64 builds alongside amd64. Proxy cache projects can pass OCI referrers API requests to the upstream registry and merge the results with local ones.

[Conan 2.35.0](https://github.com/conan-io/conan/releases/tag/2.35.0) adds `self.requires("name/version", git="<org/repo_name>")`, which resolves a dependency directly against a GitHub repository with no Conan server involved. A new `core.cache:root_database_folder` conf stores the cache database separately from package files.

[PDM 2.29.8](https://github.com/pdm-project/pdm/releases/tag/2.29.8) reads lock targets from `tool.pdm.lock.targets` in `pyproject.toml`, and a `python.auto_install` config turns off the automatic install of a Python interpreter when no matching one is found.

Also out: [Homebrew 7.0.18](https://github.com/Homebrew/brew/releases/tag/7.0.18), [Dependabot Core 0.407.0](https://github.com/dependabot/dependabot-core/releases/tag/v0.407.0), [sbt 2.1.2](https://github.com/sbt/sbt/releases/tag/v2.1.2), [vcpkg-tool 2026-11-30](https://github.com/microsoft/vcpkg-tool/releases/tag/2026-11-30)

## Elsewhere

[An introduction to wheel variants for Python package maintainers](https://astral.sh/blog/wheel-variants-for-maintainers) (Sara Sklenka, Astral) explains how to publish several builds of one release under PEPs 817, 825 and 850. Each wheel includes a `variant.json` listing properties such as `nvidia :: cuda_version_lower_bound :: 13.0`, and provider plugins report which values the host supports.

The installer keeps the wheels whose every declared feature has a supported value, then ranks them by namespace order. PEP 825 is provisionally accepted and PEP 850 is a draft. uv 0.13.8 and above has the selection logic behind the `wheel-variants` preview feature.

npm added [Staged Publishing Plans](https://github.blog/changelog/2026-11-30-npm-batch-approval-releases-for-staged-packages), which group staged versions of several packages into one batch released under a single 2FA approval. The approval is bound to the exact set of packages and versions shown. Before this, a monorepo release needed one challenge per package, and some packages could be live before the siblings they depend on.

Alpha-Omega's Security Engineers in Residence programme now has a site at [seirs.dev](https://seirs.dev). It lists 26 engineers across 11 ecosystems, including PHP, Ruby, Rust, Perl/CPAN, Erlang/Elixir and JavaScript. The programme started in May 2026 with six-month engagements and has been renewed for six more. Volker Dusch [says](https://phpc.social/@edorian/117695475439671595) his PHP Foundation work is listed there.

[piwheels passed one billion wheel downloads](https://blog.piwheels.org/2026/11/one-billion-downloads/) since 2017, after Ben Nuttall loaded missing records into the download database. It has also served over 75 million metadata files since April, and most downloads come from the Raspberry Pi 4 that hosts the main site.

[Limited Maintenance in December](https://meiert.com/blog/december/) (Jens Oliver Meiert). He is limiting releases of his open source projects for the month to draw attention to underfunded maintainers, a reduced form of the no-maintenance month he proposed last year, and invites other maintainers to join in.

Josh Bressers [talked to Thomas Strömberg](https://opensourcesecurity.io/2026/2026-11-thomas-atomdrift/) on the Open Source Security podcast about Atomdrift, an open source malware scanner built on an ensemble of published ML models, one per file type, with LLM analysis as a second check.

[Early Adoption, Use, and Maintenance of the Agent Package Manager in Open-Source Software](https://arxiv.org/abs/2611.40659v1) (Napasorn Lapprakobkit et al., arXiv) studies 126 GitHub repositories that use Microsoft's Agent Package Manager. Of the 127 manifests that declare an APM dependency, 82 declare three or fewer, and 99 of the repositories did not modify any local agent files.

## git-pkgs

I tagged 14 repos this week:

- [archives v0.12.0](https://github.com/git-pkgs/archives/releases/tag/v0.12.0)
- [certs v0.1.1](https://github.com/git-pkgs/certs/releases/tag/v0.1.1)
- [changelog v0.3.0](https://github.com/git-pkgs/changelog/releases/tag/v0.3.0)
- [gitignore v1.4.0](https://github.com/git-pkgs/gitignore/releases/tag/v1.4.0)
- [managers v0.14.0](https://github.com/git-pkgs/managers/releases/tag/v0.14.0)
- [manifests v0.15.0](https://github.com/git-pkgs/manifests/releases/tag/v0.15.0)
- [purl v0.3.0](https://github.com/git-pkgs/purl/releases/tag/v0.3.0)
- [purl2swhid v0.1.1](https://github.com/git-pkgs/purl2swhid/releases/tag/v0.1.1)
- [registries v0.15.0](https://github.com/git-pkgs/registries/releases/tag/v0.15.0)
- [resolve v0.3.0](https://github.com/git-pkgs/resolve/releases/tag/v0.3.0)
- [sarif v0.2.0](https://github.com/git-pkgs/sarif/releases/tag/v0.2.0)
- [sbom v0.2.0](https://github.com/git-pkgs/sbom/releases/tag/v0.2.0)
- [skills v0.2.2](https://github.com/git-pkgs/skills/releases/tag/v0.2.2)
- [vulns v0.3.0](https://github.com/git-pkgs/vulns/releases/tag/v0.3.0)

Send links for next week to [@andrewnez@mastodon.social](https://mastodon.social/@andrewnez).
