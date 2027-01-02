---
layout: post
title: "This Week in Package Management: 2 January 2027"
date: 2027-01-02 10:00 +0000
description: "Releases, advisories, and articles from across the package management world"
tags:
  - package-managers
  - weekly
  - twipm
---

This week's package management news, gathered from the [package manager OPML feed collection](https://github.com/ecosyste-ms/package-managers-opml), my posts and boosts on [Mastodon](https://mastodon.social/@andrewnez), and anything people sent me. Version control and forge news is in the Wednesday [This Week in Source Control](/2026/12/30/this-week-in-source-control.html) roundup.

## Security

[PDM 2.30.1](https://github.com/pdm-project/pdm/releases/tag/2.30.1) fixes four advisories, three of them rated high:

- [GHSA-3mq8-wwr6-jfm7](https://github.com/pdm-project/pdm/security/advisories/GHSA-3mq8-wwr6-jfm7): the metadata cache shared by all of a user's projects was keyed by package name and version alone. After one project resolved from an attacker's index, that index's dependency list for a package was used in other projects, which put extra packages in their lock files. Cached metadata is now separated by package source and distribution file.
- [GHSA-f22x-f46x-q2fh](https://github.com/pdm-project/pdm/security/advisories/GHSA-f22x-f46x-q2fh): `pdm publish` requested the CI's OIDC identity token for an upload URL set only in the project's `pdm.toml` and posted it there.
- [GHSA-4h9r-gp7f-qrpf](https://github.com/pdm-project/pdm/security/advisories/GHSA-4h9r-gp7f-qrpf): a `pre_invoke` script in a cloned repository's `pyproject.toml` ran before almost any command, including `pdm config` and `pdm cache info`, even with `PDM_SKIP_HOOKS` set. PDM 2.30.1 removes `pre_invoke` as a project script name.
- [GHSA-6893-4x24-r6vg](https://github.com/pdm-project/pdm/security/advisories/GHSA-6893-4x24-r6vg), rated medium: a dependency URL in a downloaded package's metadata could contain `${GITHUB_TOKEN}`. PDM filled in the value from the user's environment during `pdm lock` and requested the URL.

[Poetry 2.5.4](https://github.com/python-poetry/poetry/releases/tag/2.5.4) fixes five advisories in its handling of git dependencies:

- [GHSA-h6f9-3gvr-qp8j](https://github.com/python-poetry/poetry/security/advisories/GHSA-h6f9-3gvr-qp8j), rated medium: `poetry install` resolved the locked commit id as a tag or branch name first, then as a commit. Anyone who could push such a ref to the dependency's repository could replace the locked commit. Gitea, Forgejo and plain git servers can accept 40-character hexadecimal ref names, which GitHub and GitLab reject.
- [GHSA-wpfg-q5qc-xrvw](https://github.com/python-poetry/poetry/security/advisories/GHSA-wpfg-q5qc-xrvw), rated medium: an abbreviated commit hash in `rev` resolved to the first remote ref with that prefix, including the refs GitHub creates for pull requests. Anyone could open a pull request with a matching commit and have Poetry lock it. Abbreviated hashes now resolve only to commits reachable from a branch or tag, and the Poetry maintainers now recommend full hashes in the docs.
- [GHSA-55rv-456q-4qfq](https://github.com/python-poetry/poetry/security/advisories/GHSA-55rv-456q-4qfq), rated medium: with the system git client, Poetry cloned the submodules recorded in the default branch of a git dependency and installed them with the locked commit.
- [GHSA-qwhh-f6jf-r4gr](https://github.com/python-poetry/poetry/security/advisories/GHSA-qwhh-f6jf-r4gr), rated low: a git dependency with a symlink as a submodule path could modify another local git repository.
- [GHSA-q63f-h45w-6qwq](https://github.com/python-poetry/poetry/security/advisories/GHSA-q63f-h45w-6qwq), rated low: a git dependency URL ending in `/..` caused the virtual environment to be deleted.

The Poetry maintainers also published [GHSA-mfgc-569f-2wc9](https://github.com/python-poetry/poetry/security/advisories/GHSA-mfgc-569f-2wc9), rated medium, for a bug fixed in 2.5.0. When cloning a git dependency over HTTP, Poetry matched a configured package source's credentials by URL path alone. A git URL in a dependency's metadata with the same path, such as `/simple/`, received them on another host.

[pnpm 11.29.2](https://pnpm.io/blog/releases/11.29.2) and [10.34.11](https://github.com/pnpm/pnpm/releases/tag/v10.34.11) accept signatures from the [revoked Node.js release key](/2026/12/26/this-week-in-package-management.html) only on the releases it signed before the revocation. pnpm 10.34.11 also fixes a bypass of the protections added for CVE-2026-55180: JSON escapes and section headers in a project's `.npmrc` could leak environment variables through registry URLs, proxy URLs or credentials. A crafted package tarball could make `pnpm install` hang, and pnpm now rejects tarballs with invalid entry sizes.

pnpm also published [GHSA-fjv5-c46m-mwj3](https://github.com/pnpm/pnpm/security/advisories/GHSA-fjv5-c46m-mwj3), rated high, which affects 12.23.0 and 12.24.0 and is fixed in 12.25.0. The advisory lists six forms of package tarball that pnpm and npm unpack into different files, with a different `package.json` and entry file under each tool. A reviewer or malware scanner using npm-compatible tools would then see npm's version of the files while pnpm installs its own.

[Homebrew 7.0.25](https://github.com/Homebrew/brew/releases/tag/7.0.25) fixes [GHSA-gmc8-92gf-3p4g](https://github.com/Homebrew/brew/security/advisories/GHSA-gmc8-92gf-3p4g), rated high, in the macOS sandbox around formula `post_install` blocks and cask `install_steps`. The sandbox profile denied writes to `bin/brew`, but on Apple Silicon a later rule allowing writes to `bin` took precedence, and on Intel the deny rule applied to the symlink's target, so the sandbox allowed writes to the `/usr/local/bin/brew` symlink. A malicious formula or cask could replace `brew` and have its code run outside the sandbox on each later `brew` command.

Homebrew 7.0.23 fixes [GHSA-vf29-frvx-rv6m](https://github.com/Homebrew/brew/security/advisories/GHSA-vf29-frvx-rv6m), rated low, in which kegs staged by the download queue were keyed by name and version only. In a single `brew install`, a bottle from a third-party tap the user already trusted could be poured as the `homebrew/core` formula of the same name and version, with the receipt recording `homebrew/core`. Homebrew now [tracks package sources in staging and receipts](https://github.com/Homebrew/brew/pull/25167).

[OpenTofu 1.13.14](https://github.com/opentofu/opentofu/releases/tag/v1.13.14) and [1.12.16](https://github.com/opentofu/opentofu/releases/tag/v1.12.16) fix [GHSA-9jm2-7fph-28cr](https://github.com/opentofu/opentofu/security/advisories/GHSA-9jm2-7fph-28cr), rated medium. It is a further bypass of the limits on file-reading functions during `tofu init`, after the one fixed in [last week's releases](/2026/12/26/this-week-in-package-management.html). Some symlinked paths in module sources passed the check, so a third-party module could read files from disk and send their contents out during installation.

mise published advisories for two fixes covered last week:

- [GHSA-88vw-p7pp-r9v8](https://github.com/jdx/mise/security/advisories/GHSA-88vw-p7pp-r9v8), rated high: an untrusted project config could run an unpublished commit of a tool installed from Git.
- [GHSA-6mpx-394w-6p3x](https://github.com/jdx/mise/security/advisories/GHSA-6mpx-394w-6p3x), rated medium: the bundled Node.js keyring accepted the revoked release key.

## Releases

[Homebrew 7.0.23 to 7.0.25](https://github.com/Homebrew/brew/releases/tag/7.0.25) extends bottle attestations to third-party taps: a tap can [publish attestations for its bottles](https://github.com/Homebrew/brew/pull/25026), and `brew` [verifies them](https://github.com/Homebrew/brew/pull/25027) on install. `brew autoremove` also removes older versions of unneeded formulae.

[pnpm 13.0.0-alpha.1](https://github.com/pnpm/pnpm/releases/tag/v13.0.0-alpha.1) applies an override to dependencies that install the overridden package under an `npm:` alias. Earlier an override matched such a dependency only by its alias name, so pnpm still installed a vulnerable version requested under an alias. The prerelease also adds an experimental `scanner` export to the pnpmfile, where a scanner that implements Bun's Security Scanner API can block dependency installs before linking.

[mise 2026.12.18 to 2027.1.1](https://github.com/jdx/mise/releases/tag/v2027.1.1) gives its experimental update pull requests working defaults. A bare `mise upgrade --pr` opens one pull request each for tools, Cargo, npm, Go, Bundler, uv, GitHub Actions and Docker images, and lists the advisories each update fixes. Updates wait seven days after release by default, except security fixes. A `[flake]` section in `mise.toml` now loads a project's Nix flake dev shell, including on machines without Nix.

[Renovate 45.55.0 to 45.61.2](https://github.com/renovatebot/renovate/releases/tag/45.61.2) [supports `minimumReleaseAge` for Terraform lock files](https://github.com/renovatebot/renovate/issues/42326).

Also out: [NuGet Client 8.3.0.28](https://github.com/NuGet/NuGet.Client/releases/tag/8.3.0.28), [MacPorts 2.13.0 beta 2](https://github.com/macports/macports-base/releases/tag/v2.13.0-beta2)

## Articles

In [The anacron backdoor](https://ygreky.com/2026/12/the-anacron-backdoor/), Marta Rybczynska traces how the code [disclosed last week](/2026/12/26/this-week-in-package-management.html) was added to Debian. The patch changed 11 files and added 1,668 lines, including its own Base64 and SHA-256 implementations with no precise reference to the source they came from. It went into Debian's packaging of a tool whose last upstream release was in June 2000.

Rybczynska compares the case with xz, where the attacker spent two years gaining commit access. The anacron code needed one accepted patch and was in Debian for over a year. She relates both to Article 13(5) of the Cyber Resilience Act, which from December 2027 requires manufacturers to exercise due diligence on the third-party components they integrate, which covers distribution patches.

In [The Nix store is an effect](https://fzakaria.com/2026/12/29/the-nix-store-is-an-effect), Farid Zakaria uses the effect system of the Blood language to declare a function's access to the Nix store in its type. A `Store` effect allows reads under `/nix/store` only, and the compiler rejects a function declared with `Store` that reads `/etc/hostname`. Because store paths are immutable, Zakaria suggests a future version of Blood could evaluate such reads at compile time.

In [Break or die](https://fzakaria.com/2026/12/30/break-or-die), Zakaria argues that backwards compatibility has stopped being an advantage for a programming language, citing fast migrations of Ruby and Python codebases to Rust at Shopify and Anthropic. He restates his view that semantic versioning is a poor predictor of breakage and that living at HEAD is the only viable strategy for libraries, and extends it to languages.

## Papers

[Mostly Stable: On the Health and Evolution of the 28 Year Old R Ecosystem](https://arxiv.org/abs/2612.45205) (Florian Sihler et al., arXiv, accepted at ICSE 2027) analyses every R package on CRAN from January 1998 to April 2026. Median package size and complexity are flat over the period, while dependency graphs deepen and fewer releases constrain their dependencies.

The authors found breaking API changes undisclosed in minor and patch versions, and about 53% of packages with such a change ship without tests. The packages of 14 maintainers account for half of all downloads.

[Death Is Not the End: A Longitudinal Study on the Impact of Automatic Updates on Container Vulnerability Lifespans](https://arxiv.org/abs/2612.42211) (Simge Tekin et al., arXiv) covers six years of official Docker repositories: over 9,000 CVEs across 137 applications and 756,313 images. 78% of vulnerabilities inherited from a base image are still present 30 days after disclosure. The main cause is an upstream image reaching end of life, which stops automated rebuilds, so 11% of inherited vulnerabilities persist after a fix is available.

[LLM-Based High-Precision Detection of Vulnerable Method APIs in Third-Party Libraries](https://arxiv.org/abs/2612.42349) (Geng Li et al., arXiv) studies 627 vulnerable methods across 184 Java libraries. Only 10% of the CVE descriptions name both the vulnerable class and method, and 73% omit the location. Of the methods edited by a vulnerability-fixing commit, 15% are vulnerable, so composition analysis tools that flag every edited method produce false positives. The authors' VMSpot tool ranks a fix commit's methods against the CVE description with an LLM.

## Elsewhere

[Caravan](https://caravan.cpanmin.us/) is a new Perl dependency manager in a single Rust binary, from the author of cpanm, Carton and Carmel. It reads and writes the same `cpanfile` and `cpanfile.snapshot` as Carton and Carmel. Distributions build in parallel and are shared between projects. Caravan records a SHA-256 checksum for each CPAN archive, and `caravan audit` checks the snapshot against the CPAN Security Group's advisories. `--cooldown 3d` restricts version selection to uploads at least three days old.

Revision 7036 of the CRAN Repository Policy, tracked in Dirk Eddelbuettel's [crp repository](https://github.com/eddelbuettel/crp/commit/62325596232d2c16bf020a17df1f1ccd313e54ee), limits new submissions: "It is not acceptable to submit more than two new packages per author or maintainer to CRAN within 30 days. Functionality of one field should be carefully consolidated within one package."

ecosyste.ms [will remove the embedded `repo_metadata.tags` array](https://blog.ecosyste.ms/2027/01/01/package-git-tags.html) from Packages API responses on 1 February 2027. The same tags are available from the paginated endpoint at each package's top-level `tags_url`. In a test with 250 popular npm packages, removing the arrays cut the response from 33.7 MB to 7.5 MB.

Alejandro Colomar [has stopped work](https://lwn.net/ml/all/ay2sbs7hA4yy04_x@devuan/) on the Linux man-pages project and the shadow project. The sponsorship that paid for two years of man-pages maintenance went from five sponsors to three with no increase in the amount, and Google's funding for his work on shadow has ended. Colomar is asking companies with an interest in either project to sponsor the work.

## git-pkgs

I tagged [cwe v0.1.3](https://github.com/git-pkgs/cwe/releases/tag/v0.1.3), [licenses v0.11.1](https://github.com/git-pkgs/licenses/releases/tag/v0.11.1), [proxy v0.13.1](https://github.com/git-pkgs/proxy/releases/tag/v0.13.1), [purl v0.3.2](https://github.com/git-pkgs/purl/releases/tag/v0.3.2) and [vers v0.8.1](https://github.com/git-pkgs/vers/releases/tag/v0.8.1).

Send links for next week to [@andrewnez@mastodon.social](https://mastodon.social/@andrewnez).
