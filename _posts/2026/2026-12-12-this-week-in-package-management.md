---
layout: post
title: "This Week in Package Management: 12 December 2026"
date: 2026-12-12 10:00 +0000
description: "Releases, advisories, and articles from across the package management world"
tags:
  - package-managers
  - weekly
  - twipm
---

This week's package management news, gathered from the [package manager OPML feed collection](https://github.com/ecosyste-ms/package-managers-opml), my posts and boosts on [Mastodon](https://mastodon.social/@andrewnez), and anything people sent me. Version control and forge news is in the Wednesday [This Week in Source Control](/2026/12/09/this-week-in-source-control.html) roundup.

## Security

Two HashiCorp bot accounts pushed branches to 12 `hashicorp` repositories on 5 December, with GitHub Actions workflows and Go tests that sent CI secrets to outside servers, [Aikido reports](https://www.aikido.dev/blog/stolen-hashicorp-release-keys-users-at-risk). Run logs show credentials leaving the CI of Vault, Packer, dev-portal and the AWS, Google and Azure Terraform providers. They appear to include HashiCorp's release keys, the credentials for its Signore signing service, an Artifactory token and a Terraform Registry sync token.

HashiCorp reports in bulletin [HCSEC-2026-64](https://discuss.hashicorp.com/t/hcsec-2026-64-security-update-regarding-hashicorp-ci-systems/78844) that it has found no evidence that published releases were compromised, and that it is restricting new releases while it rotates credentials. It recommends committing Terraform dependency lock files and pausing automated upgrades of Terraform, providers and other HashiCorp software. Aikido found no malicious code on any default branch, release branch or release.

The hex.pm exploit of 23 November came from a security researcher's AI agent, the Hex team writes in its [security incident follow-up](https://hex.pm/blog/security-incident-follow-up). The agent was meant to test a local copy of hex.pm and ran its proof of concept against the real one.

All 69 exploit requests match commands in the researcher's logs. The commands printed configuration and one secret in full, and none queried the database. Nothing recorded what was typed in a 76-second shell the researcher opened by hand, so the Hex team still advises changing passwords and two-factor secrets.

The compromised servers could read the registry signing key, so Hex is replacing it. Signing keys are now held in a key management service and published in a signed list that expires after 30 days, under root keys kept offline on hardware tokens. [Hex 2.8.0](https://github.com/hexpm/hex/releases/tag/v2.8.0) verifies the registry with three root keys, two of which have to sign, and mirrors of Hex.pm need to serve the new key files.

Hex 2.8.0 also fixes [GHSA-32v6-xv6r-7w2f](https://github.com/hexpm/hex/security/advisories/GHSA-32v6-xv6r-7w2f) and [GHSA-f4x4-qhcf-rrwh](https://github.com/hexpm/hex_core/security/advisories/GHSA-f4x4-qhcf-rrwh), where a URL from the API server could run commands through `cmd` on Windows when Hex opened it in a browser.

[Helm 4.3.3 and 3.22.2](https://helm.sh/blog/security-release-v4.3.3-v3.22.2) fix seven advisories that untrusted charts, chart repositories or registries named in a chart's dependencies could exploit. The one rated High, [GHSA-7jrj-346p-74mh](https://github.com/helm/helm/security/advisories/GHSA-7jrj-346p-74mh), let a repository write content into Helm 4's content cache under another repository's chart digest. Helm 4 now hashes every downloaded chart and compares it with the digest in the repository index.

After these releases, credentials passed with `--username` and `--password` go only to the registry named on the command line. Helm previously sent them to every OCI registry a chart's dependencies named. `helm dependency build --verify` requires a provenance file for every dependency, and a `$ref` in `values.schema.json` is limited to the same document and the chart's own schema.

[Chocolatey 2.8.0](https://github.com/chocolatey/choco/releases/tag/2.8.0) and [1.4.9](https://github.com/chocolatey/choco/releases/tag/1.4.9) ship a security update of the bundled 7-Zip executables to 26.06.

## Releases

[pnpm 12.28.0](https://pnpm.io/blog/releases/12.28.0) installs `aqua:` and `gh-release:` tools globally, so `pnpm add -g just@aqua:casey/just` links the tool's commands into the global bin directory. It also fixes [RUSTSEC-2026-0650](https://rustsec.org/advisories/RUSTSEC-2026-0650.html), a stack overflow that crafted JSON such as a malicious registry response could trigger.

[mise 2026.12.4 to 2026.12.5](https://github.com/jdx/mise/releases/tag/v2026.12.5) adds the experimental [`mise skills add`](https://github.com/jdx/mise/pull/16536), which writes an agent skill from a GitHub URL into the config and records it in `mise.lock`. A skill's `version` key is matched against the repository's GitHub releases with the same rules as `github:` tools, and `minimum_release_age` applies by publish date.

[sbt 1.13.2](https://github.com/sbt/sbt/releases/tag/v1.13.2) sends an sbt User-Agent on requests to Maven Central and adds resolver helpers for Google's Maven Central mirrors.

[pipx 1.19.3](https://github.com/pypa/pipx/releases/tag/1.19.3) checks a wheel record's digest before exposing console scripts from a package's entry-point metadata. During maintenance it refuses to run an existing environment's interpreter when another account can change it.

[Poetry 2.5.3](https://github.com/python-poetry/poetry/releases/tag/2.5.3) fixes `poetry lock` writing overlapping markers for two locked versions of the same package, which installed both versions into one environment.

[Renovate 45.16.0 to 45.22.0](https://github.com/renovatebot/renovate/releases/tag/45.22.0) [raises OSV vulnerability alerts for a build's Gradle version](https://github.com/renovatebot/renovate/pull/48621). The alerts cover the Gradle Wrapper and the `gradle-version` input of `setup-gradle`. The `gitlabci-include` manager [pins `include:project` refs to commit SHAs](https://github.com/renovatebot/renovate/pull/48646) and writes the tag or branch name in a trailing comment.

Also out: [Homebrew 7.0.20](https://github.com/Homebrew/brew/releases/tag/7.0.20), [Dependabot Core 0.408.0](https://github.com/dependabot/dependabot-core/releases/tag/v0.408.0), [Maven 3.10.3](https://github.com/apache/maven/releases/tag/maven-3.10.3), [Deno 2.9.9](https://github.com/denoland/deno/releases/tag/v2.9.9).

## Articles

[Dependencies as Faustian bargains](https://blog.khinsen.net/posts/2026/12/07/faustian-bargains.html) (Konrad Hinsen) argues that whoever controls a dependency has power over the developers who use it and over their users, with the end of Python 2 as his open source example. He names standardisation and participative governance as the defences other branches of technology have, and finds both rare in software since the 2000s.

[Reproducible Builds in November 2026](https://reproducible-builds.org/reports/2026-11/) covers Bernhard M. Wiedemann's proposed updates to the `SOURCE_DATE_EPOCH` specification and four new papers. The authors of one, DebTrace, analysed ten years of Debian `.buildinfo` records. They report that reproducibility reaches roughly 97%, and that 70% of packages in the latest stable release can be verified end to end from version control commit to published `.deb`.

Private Packagist now provides a publication time for every version, according to [What's new in Private Packagist, December 2026](https://blog.packagist.com/whats-new-in-private-packagist-december-2026-update/) (Packagist blog). Composer 2.11's cooldown policy uses that time to work out which versions fall inside the cooldown period. A separate organisation-wide cooldown setting hides versions published inside the configured period from Composer.

## Elsewhere

[apt-transport-oci 0.2](https://github.com/AkihiroSuda/apt-transport-oci/releases/tag/v0.2.0), Akihiro Suda's `apt-get` plugin for installing `.deb` packages from an OCI registry such as `ghcr.io`, downloads concurrently, resumes partial downloads and fetches files by digest. The plugin is packaged in Debian 14 and Ubuntu 26.04.

[Peer Production](https://mako.cc/copyrighteous/peer-production-the-book) is an open access book from MIT Press by Benjamin Mako Hill, Christian Pentzold and Aaron Shaw, on the model of collaboration behind Wikipedia and much free and open source software. Its final chapter covers current pressures on these projects, among them companies adopting parts of the model for private gain and AI reducing both readership and contributions.

## git-pkgs

I tagged [archives v0.13.0](https://github.com/git-pkgs/archives/releases/tag/v0.13.0) and [spdx v0.3.7](https://github.com/git-pkgs/spdx/releases/tag/v0.3.7).

Send links for next week to [@andrewnez@mastodon.social](https://mastodon.social/@andrewnez).
