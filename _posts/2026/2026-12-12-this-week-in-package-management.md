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

Trail of Bits and OpenAI [disclosed unpatched vulnerabilities in orjson](https://blog.trailofbits.com/2026/12/10/unpatched-critical-vulnerabilities-in-orjson/), a Python JSON library downloaded around eight million times a day, with about 3,000 direct and 17,000 indirect dependents. Serialising untrusted data can lead to arbitrary code execution, and a weak hash in the key cache lets crafted JSON change what later `orjson.loads` calls return. Releases from 3.10.6 to the current 3.13.0 are affected, and older ones may be too.

Trail of Bits first wrote to the maintainer on 6 August, followed by OpenAI, CERT and Seth Larson of the PSF, and both orjson releases shipped since then contain the same vulnerabilities. Trail of Bits recommends moving to the standard library `json` module or `pydantic_core`.

It has also published meteorjson, a fork with the same API that it will patch until 31 May 2027. Michał Górny [set out the options for conda-forge](https://github.com/conda-forge/orjson-feedstock/issues/156), where the available fixes are meteorjson commits made after the rename.

Two HashiCorp bot accounts pushed branches to 12 `hashicorp` repositories on 5 December, with GitHub Actions workflows and Go tests that sent CI secrets to outside servers, [Aikido reports](https://www.aikido.dev/blog/stolen-hashicorp-release-keys-users-at-risk). Run logs show credentials leaving the CI of Vault, Packer, dev-portal and the AWS, Google and Azure Terraform providers. They appear to include HashiCorp's release keys, the credentials for its Signore signing service, an Artifactory token and a Terraform Registry sync token.

HashiCorp reports in bulletin [HCSEC-2026-64](https://discuss.hashicorp.com/t/hcsec-2026-64-security-update-regarding-hashicorp-ci-systems/78844) that it has found no evidence that published releases were compromised, and that it is restricting new releases while it rotates credentials. It recommends committing Terraform dependency lock files and pausing automated upgrades of Terraform, providers and other HashiCorp software. Aikido found no malicious code on any default branch, release branch or release.

The hex.pm exploit of 23 November came from a security researcher's AI agent, the Hex team writes in its [security incident follow-up](https://hex.pm/blog/security-incident-follow-up). The agent was meant to test a local copy of hex.pm and ran its proof of concept against the real one.

All 69 exploit requests match commands in the researcher's logs. The commands printed configuration and one secret in full, and none queried the database. Nothing recorded what was typed in a 76-second shell the researcher opened by hand, so the Hex team still advises changing passwords and two-factor secrets.

The compromised servers could read the registry signing key, so Hex is replacing it. Signing keys are now held in a key management service and published in a signed list that expires after 30 days, under root keys kept offline on hardware tokens. [Hex 2.8.0](https://github.com/hexpm/hex/releases/tag/v2.8.0) verifies the registry with three root keys, two of which have to sign, and mirrors of Hex.pm need to serve the new key files.

Hex 2.8.0 also fixes [GHSA-32v6-xv6r-7w2f](https://github.com/hexpm/hex/security/advisories/GHSA-32v6-xv6r-7w2f) and [GHSA-f4x4-qhcf-rrwh](https://github.com/hexpm/hex_core/security/advisories/GHSA-f4x4-qhcf-rrwh), where a URL from the API server could run commands through `cmd` on Windows when Hex opened it in a browser.

[Helm 4.3.3 and 3.22.2](https://helm.sh/blog/security-release-v4.3.3-v3.22.2) fix seven advisories that untrusted charts, chart repositories or registries named in a chart's dependencies could exploit. The one rated High, [GHSA-7jrj-346p-74mh](https://github.com/helm/helm/security/advisories/GHSA-7jrj-346p-74mh), let a repository write content into Helm 4's content cache under another repository's chart digest. Helm 4 now hashes every downloaded chart and compares it with the digest in the repository index.

After these releases, credentials passed with `--username` and `--password` go only to the registry named on the command line. Helm previously sent them to every OCI registry a chart's dependencies named. `helm dependency build --verify` requires a provenance file for every dependency, and a `$ref` in `values.schema.json` is limited to the same document and the chart's own schema.

[Composer 2.11.4](https://github.com/composer/composer/releases/tag/2.11.4) fixes [GHSA-9hpw-685q-356f](https://github.com/composer/composer/security/advisories/GHSA-9hpw-685q-356f), rated High: Composer 2.9.6 to 2.11.3 loaded a project's own classes to register `composer.json` scripts as commands, so PHP code in an untrusted project could run despite `--no-plugins` and `--no-scripts`.

Both 2.11.4 and [2.2.34](https://github.com/composer/composer/releases/tag/2.2.34) fix git running a `core.fsmonitor` command set in a package's or project's git config. They also refuse Perforce sources with files below a symlink, and fix the code paths where source references starting with a dash reached VCS commands.

Packagist.org [now imports security advisories directly from the GitHub repositories](https://blog.packagist.com/packagist-org-now-imports-security-advisories-directly-from-github-repositories/) of its packages. A maintainer's advisory now appears in `composer audit` as soon as it is published. Until now it appeared after GitHub Advisory Database review, which Packagist puts at weeks, and for some advisories months. Packagist accepts a repository's advisories only for packages of its own vendor.

The import is also backfilling older advisories, so `composer audit` will report more advisories until the backfill completes, and `composer update`, which has blocked versions with advisories by default since 2.9, may select different versions.

[Docker Engine 29.10.2](https://github.com/moby/moby/releases/tag/docker-v29.10.2) updates BuildKit to 0.35.2, which fixes nine CVEs, among them build cache poisoning through ambiguous Git references and unsigned content appended to signed Git tag messages. The Docker CLI now uses hybrid post-quantum TLS key exchange by default.

[Chocolatey 2.8.0](https://github.com/chocolatey/choco/releases/tag/2.8.0) and [1.4.9](https://github.com/chocolatey/choco/releases/tag/1.4.9) ship a security update of the bundled 7-Zip executables to 26.06.

## Releases

[pnpm 12.28.0 to 12.29.0](https://pnpm.io/blog/releases/12.29.0) adds direct-dependency selectors to `pnpm install --filter`, so a CI job can run `--filter ".>eslint"` to install that one dependency from the lockfile. pnpm now resolves the crates it builds to releases at least `minimumReleaseAge` old, with the publish time read from the Cargo index.

[12.28.0](https://pnpm.io/blog/releases/12.28.0) fixes [RUSTSEC-2026-0650](https://rustsec.org/advisories/RUSTSEC-2026-0650.html), a stack overflow that crafted JSON such as a malicious registry response could trigger. [11.29.1](https://github.com/pnpm/pnpm/releases/tag/v11.29.1) and [10.34.10](https://github.com/pnpm/pnpm/releases/tag/v10.34.10) backport security fixes, including reading a tarball's directory entries the way npm does, so both clients install the same files from a crafted tarball.

[uv 0.13.14](https://github.com/astral-sh/uv/releases/tag/0.13.14) can generate and upload PyPI attestations during trusted publishing when the `pypi-attestations` preview feature is enabled. `uv publish` [requests a short-lived certificate](https://github.com/astral-sh/uv/pull/23422) from Sigstore's Fulcio for the CI job's OIDC identity.

[RubyGems and Bundler 4.1.2](https://blog.rubygems.org/2026/12/09/4.1.2-released.html) [compare a cached `.gem`](https://github.com/ruby/rubygems/pull/10197) with the SHA256 checksum in the resolving source's compact index before `gem install` reuses it. Until now a file cached from one source could be installed for another. `gem cert --build` [creates ML-DSA-65 keys](https://github.com/ruby/rubygems/pull/10174) for signing gems by default, and `-A RSA` selects RSA. The release includes performance changes that I wrote, among them [reusing compact index metadata](https://github.com/ruby/rubygems/pull/10180) when installing several gems.

[vlt 1.10.0](https://github.com/vltpkg/vltpkg/releases/tag/v1.10.0) adds `vlt audit` to check installed dependencies for malware and vulnerabilities. A second new command, `vlt diff lockfile`, reports a lockfile diff in terms of the dependency graph. vlt is also built as Debian and Fedora packages, published to `pkg.vlt.io`.

[winget 1.30.320](https://github.com/microsoft/winget-cli/releases/tag/v1.30.320), the first stable release of 1.30, makes source priority a stable feature. `install` accepts `--ignore-unavailable`, which installs the remaining packages when some are missing from the configured sources.

[mise 2026.12.4 to 2026.12.6](https://github.com/jdx/mise/releases/tag/v2026.12.6) adds the experimental [`mise skills add`](https://github.com/jdx/mise/pull/16536), which writes an agent skill from a GitHub URL into the config and records it in `mise.lock`. A skill's `version` key is matched against the repository's GitHub releases with the same rules as `github:` tools, and `minimum_release_age` applies by publish date.

[sbt 1.13.2](https://github.com/sbt/sbt/releases/tag/v1.13.2) sends an sbt User-Agent on requests to Maven Central and adds resolver helpers for Google's Maven Central mirrors.

[pipx 1.19.3 to 1.20.0](https://github.com/pypa/pipx/releases/tag/1.20.0) checks a wheel record's digest before exposing console scripts from a package's entry-point metadata. During maintenance it refuses to run an existing environment's interpreter when another account can change it.

[Poetry 2.5.3](https://github.com/python-poetry/poetry/releases/tag/2.5.3) fixes `poetry lock` writing overlapping markers for two locked versions of the same package, which installed both versions into one environment.

[Renovate 45.16.0 to 45.28.5](https://github.com/renovatebot/renovate/releases/tag/45.28.5) [raises OSV vulnerability alerts for a build's Gradle version](https://github.com/renovatebot/renovate/pull/48621). The alerts cover the Gradle Wrapper and the `gradle-version` input of `setup-gradle`. It also adds managers for [Elm](https://github.com/renovatebot/renovate/pull/40798) and for [Erlang's rebar](https://github.com/renovatebot/renovate/pull/42223).

Also out: [Homebrew 7.0.20](https://github.com/Homebrew/brew/releases/tag/7.0.20), [Dependabot Core 0.408.0](https://github.com/dependabot/dependabot-core/releases/tag/v0.408.0), [Maven 3.10.3](https://github.com/apache/maven/releases/tag/maven-3.10.3), [Deno 2.9.9](https://github.com/denoland/deno/releases/tag/v2.9.9), [Gradle 9.9.4](https://github.com/gradle/gradle/releases/tag/v9.9.4) and [8.14.9](https://github.com/gradle/gradle/releases/tag/v8.14.9), [pip 26.3.1](https://github.com/pypa/pip/releases/tag/26.3.1), [NuGet Client 8.3.0.11](https://github.com/NuGet/NuGet.Client/releases/tag/8.3.0.11), [Go 1.27.5](https://github.com/golang/go/releases/tag/go1.27.5) and [1.26.12](https://github.com/golang/go/releases/tag/go1.26.12).

## Articles

[Dependencies as Faustian bargains](https://blog.khinsen.net/posts/2026/12/07/faustian-bargains.html) (Konrad Hinsen) argues that whoever controls a dependency has power over the developers who use it and over their users, with the end of Python 2 as his open source example. He names standardisation and participative governance as the defences other branches of technology have, and finds both rare in software since the 2000s.

[Reproducible Builds in November 2026](https://reproducible-builds.org/reports/2026-11/) covers Bernhard M. Wiedemann's proposed updates to the `SOURCE_DATE_EPOCH` specification and four new papers. The authors of one, DebTrace, analysed ten years of Debian `.buildinfo` records. They report that reproducibility reaches roughly 97%, and that 70% of packages in the latest stable release can be verified end to end from version control commit to published `.deb`.

Private Packagist now provides a publication time for every version, according to [What's new in Private Packagist, December 2026](https://blog.packagist.com/whats-new-in-private-packagist-december-2026-update/) (Packagist blog). Composer 2.11's cooldown policy uses that time to work out which versions fall inside the cooldown period. A separate organisation-wide cooldown setting hides versions published inside the configured period from Composer.

In [PHP and Post-Quantum Cryptography: Where We Stand](https://thephp.foundation/blog/2026/12/08/php-and-post-quantum-cryptography-where-we-stand/), the PHP Foundation reports that outgoing TLS connections on every supported PHP version negotiate the hybrid X25519MLKEM768 group when PHP and libcurl are built against OpenSSL 3.5 or later. Signatures on PHP releases, on PHAR archives and in the tooling around PHP use classical algorithms, and the Foundation expects those to take longest to change.

## Elsewhere

The [Package Management devroom schedule for FOSDEM 2027](/2026/12/11/package-management-devroom-at-fosdem-2027-schedule-announced.html) includes William Woodruff's [Parser differentials: packaging pain](https://fosdem.org/2027/schedule/event/fosdem-2027-10647-parser-differentials-packaging-pain/), on tar and ZIP inputs that a registry's malware scanner and a downstream installer read differently.

npm package settings [have a new Organizations section](https://blog.github.com/changelog/2026-12-10-view-and-remove-organization-access-to-your-npm-packages/) where a maintainer can view and remove the organisations with access to a package. An organisation whose teams are all empty has access until a maintainer removes it.

GitHub [now turns off Dependabot alerts](https://blog.github.com/changelog/2026-12-08-dependabot-alerts-on-inactive-repos-on-github-com-move-to-cold-storage-ga/) on most repositories whose last activity is more than a year old. Existing alerts are archived, and a push to any branch or tag turns alerts back on and restores them.

OpenFreeMap's maintainer [reports that GitHub Sponsors has not paid out the project's one-time sponsorships](https://hyperknot.com/blog/github-sponsors-fee-bug/). On a $1,000 donation from an organisation the project received $60, the 6% processing fee, and on personal donations it received $0, with about $5,400 unpaid in total since September 2024. The author asks other maintainers to compare their Sponsors activity feed with their transaction export.

The Institute for Research Software, formerly the Software Sustainability Institute, [joined the Open Source for Science Fund](https://www.software.ac.uk/news/new-collaboration-and-old-question-does-research-software-funding-work) as an institutional partner. Their first joint post summarises a session at IRSC 2026 on how funders evaluate research software funding programmes.

[apt-transport-oci 0.2](https://github.com/AkihiroSuda/apt-transport-oci/releases/tag/v0.2.0), Akihiro Suda's `apt-get` plugin for installing `.deb` packages from an OCI registry such as `ghcr.io`, downloads concurrently, resumes partial downloads and fetches files by digest. The plugin is packaged in Debian 14 and Ubuntu 26.04.

[Peer Production](https://mako.cc/copyrighteous/peer-production-the-book) is an open access book from MIT Press by Benjamin Mako Hill, Christian Pentzold and Aaron Shaw, on the model of collaboration behind Wikipedia and much free and open source software. Its final chapter covers current pressures on these projects, among them companies adopting parts of the model for private gain and AI reducing both readership and contributions.

## git-pkgs

I tagged [archives v0.13.0](https://github.com/git-pkgs/archives/releases/tag/v0.13.0) and [spdx v0.3.7](https://github.com/git-pkgs/spdx/releases/tag/v0.3.7).

Send links for next week to [@andrewnez@mastodon.social](https://mastodon.social/@andrewnez).
