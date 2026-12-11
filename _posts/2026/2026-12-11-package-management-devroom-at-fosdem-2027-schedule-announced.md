---
layout: post
title: "Package Management Devroom at FOSDEM 2027: Schedule Announced"
date: 2026-12-11 12:00 +0000
description: "An afternoon of package management talks at FOSDEM 2027"
tags:
  - package-managers
  - fosdem
  - conferences
---

The [schedule](https://fosdem.org/2027/schedule/track/package-management/) for the Package Management devroom at FOSDEM 2027 has been published, with nine talks that Wolf Vollprecht, Vlad Miricioiu, Travis Hathaway and I picked from the [call for participation](/2026/10/26/package-management-devroom-at-fosdem-2027-call-for-participation.html). The devroom runs on Sunday 31 January 2027 from 13:15 to 16:55 in room H.1301 (Cornil), which seats 189, the biggest room we've ever had.

### [Parser differentials: packaging pain](https://fosdem.org/2027/schedule/event/fosdem-2027-10647-parser-differentials-packaging-pain/)
*William Woodruff / 13:15-13:35*

A parser differential is two implementations of a format reading the same input differently. William covers how differentials in tar and ZIP let an attacker build an archive that passes a malware scanner or registry check and unpacks to malicious files in a downstream tool. William uses real examples from Python and Rust and ends with defences that registries and package managers can add.

### [A year in the life of a registry security engineer](https://fosdem.org/2027/schedule/event/fosdem-2027-13163-a-year-in-the-life-of-a-registry-security-engineer/)
*Adam Harvey / 13:40-14:00*

Adam spoke last year about [a single phishing incident](https://archive.fosdem.org/2026/schedule/event/GFA3RJ-a_phishy_case_study/) on crates.io, and this year he covers twelve months of them: how many incidents there were, which were novel, and which were routine enough to automate. He'll also talk about using [decision models to classify packages](https://rustfoundation.org/media/needles-haystacks-and-numbers-between-0-and-1/) and about the registry's tooling and communication with downstream users.

### [Seeing With Spex](https://fosdem.org/2027/schedule/event/fosdem-2027-11671-seeing-with-spex/)
*mhoye / 14:05-14:25*

Spex builds on SELF, a SQLite-as-ELF executable based on Fareed Zakaria's observation that the ELF format is almost a database. mhoye looks at what else next to the executable is almost a database, and how an extensible executable format could make software easier to deploy, audit and understand.

### [Trust, but Quarantine](https://fosdem.org/2027/schedule/event/fosdem-2027-12258-trust-but-quarantine/)
*Mike Fiedler / 14:30-14:50*

PyPI averaged over 270 malware reports a month in 2026 and has one full-time security engineer. Quarantine blocks installs of a project while keeping its files on PyPI, and it can be undone. Reports from observers with a good track record trigger it automatically, and that automation handled more than half of malware reports before a human looked. Mike goes through a year of data on report accuracy and on how long malicious releases were installable compared with how long they took to remove. He also covers the move by attackers from typosquats to hijacked releases of popular projects, which led PyPI to quarantine individual releases and close releases to new files after 14 days.

### [Seeing around corners using package metadata and compatibility tests](https://fosdem.org/2027/schedule/event/fosdem-2027-13304-seeing-around-corners-using-package-metadata-and-compatibility-tests/)
*Dave Verwer and Paul LeMarquand / 14:55-15:15*

The Swift Package Index ran as an independent community project for six years before joining Apple in June 2026. It serves metadata for more than 12,000 packages and runs hundreds of thousands of compatibility builds a month across Swift versions and platforms including Linux, Android and Wasm. Dave and Paul cover how they manage those builds across multiple infrastructure providers, and the language regressions they find by building the open source package set against each new Swift release.

### [npm Will Sign Package with Quantum-Resistant Cryptography, and You Can Too!](https://fosdem.org/2027/schedule/event/fosdem-2027-12363-npm-will-sign-package-with-quantum-resistant-cryptography-and-you-can-too/)
*Zach Steindler / 15:20-15:40*

npm has signed packages since 2023, and NIST recommends moving to quantum-resistant algorithms by 2030. Zach presents npm's timeline and transition plan, including how much of the work Sigstore already handles. For other registry operators he covers which clients connect to the registry and how much control the registry has over them, then how to communicate a change in signing or verification policy.

### [Modeling downstream patching for Rust](https://fosdem.org/2027/schedule/event/fosdem-2027-12156-modeling-downstream-patching-for-rust/)
*Jess Izen / 15:45-16:05*

Cargo makes patching a crate awkward, partly on purpose, so that sending the fix upstream is the easier option. Commercial security services, private mirrors and Linux distributions ship patched crates anyway. Jess discusses work in the Rust ecosystem on a standard way to share security patches, including Cargo support for patched versions and delivery through public interest registries or patch feeds. Jess also covers the norms for a release published by someone other than the maintainer, and how downstreams can collaborate with the projects they patch.

### [The case for dependency solver conformance: is conda's new solver the same as your old one?](https://fosdem.org/2027/schedule/event/fosdem-2027-13022-the-case-for-dependency-solver-conformance-is-conda-s-new-solver-the-same-as-your-old-one/)
*Agriya Khetarpal / 16:10-16:30*

conda changed its default solver to the Rust-based rattler solver in November 2026, three years after libmamba replaced the classic SAT solver. Agriya presents [pytest-conda-solvers](https://github.com/conda/pytest-conda-solvers), which ports conda's solver tests into 208 YAML scenarios and runs them against all three solvers. 24 of those scenarios needed a different expected result for at least one solver, and several of the differences turned out to be bugs. One libmamba result changes in about 1 in 800 runs. The test format is independent of any one solver, and Agriya argues that other package managers could use it for theirs.

### [Is this version still supported? Making support policies machine-readable](https://fosdem.org/2027/schedule/event/fosdem-2027-11505-is-this-version-still-supported-making-support-policies-machine-readable/)
*Mikaël Barbero / 16:35-16:55*

Registries list which versions of a package exist, but which ones still get fixes is stated in prose, if at all. Mikaël presents an experimental format where a policy is a short expression such as `latest-major:2` that resolves to a VERS range from the versions and release dates a registry already has. He walks through what "major" and "pre-release" mean in each ecosystem, grace periods after a new major ships, and what a tool should return when its release list has gaps. The ecosystem profiles are first drafts and he is looking for package manager and registry maintainers to correct them.

See you in Brussels on January 31st.
