---
layout: post
title: "The Contributor Pledge"
date: 2026-11-30 11:00 +0000
description: "A public commitment to respect maintainers' time and attention"
tags:
  - open-source
  - maintainers
  - announcement
at_uri: "at://did:plc:q3moczhdry2263q35ffqqzs5/site.standard.document/3n3m2qq5s6b23"
---

I've been getting [24 Pull Requests](https://github.com/24pullrequests/24pullrequests) ready to run again this December. Since 2012 people have used it to send pull requests to open source projects in the run-up to Christmas, and the maintainers on the receiving end never signed up for any of it. A pull request is now quick to generate and as slow as ever to review. Back in February I wrote about [leaving a fix on my fork](/2026/02/13/respectful-open-source.html) because the maintainer was already overloaded.

So this year, before encouraging thousands of people to open PRs, I opened [a pull request](https://github.com/24pullrequests/24pullrequests/pull/5165) of my own. It adds a short set of guidelines about maintainers' time and attention, such as reading the project's contributing rules and sending only changes you have tested, and requires every signed-in user to agree to them before using the site. Reading them back, I realised they applied all year round.

I showed the PR to [Vlad Miricioiu](https://vlad.website/), who I work with at the [Software Stewardship Lab](https://stewardshiplab.org). He pointed me at [How to Respectfully Contribute to Open Source](https://dev.to/opensourcepledge/how-to-respectfully-contribute-to-open-source-cbh), a post from July in which he makes most of the same points. It was published by the [Open Source Pledge](https://opensourcepledge.com), whose member companies commit publicly to paying maintainers at least $2,000 a year per developer they employ.

Later, while walking the dogs, I thought it would be good if this existed beyond one December event, and messaged him with the idea. It would be a contributor pledge, a mix of my PR and his post, that people publicly sign to say "I will follow this". Maintainers could then ask contributors to sign it, or check whether they already have. It would be the individual version of the Open Source Pledge, with a public commitment about maintainers' time in place of money. Vlad built a beautiful static site, and I turned it into a Rails app to handle signing and lookups.

### The pledge

[The Contributor Pledge](https://contributorpledge.com) launches today, open for anyone to read and sign, as an initiative of the Software Stewardship Lab, [ecosyste.ms](https://ecosyste.ms) and the Open Source Pledge. Version 1.0.0 has eight commitments, each a sentence or two long:

- Read the rules: I will read and respect the project's `CONTRIBUTING.md`, `SECURITY.md` and `CODE_OF_CONDUCT.md`.
- Make meaningful changes: I will contribute to help people, not to promote myself.
- Quality over quantity: I will send tested changes, pay attention to CI and review feedback, and keep one open PR per project at a time.
- Research before coding: I will check that a change fits the project's direction and whether it has already been discussed.
- Prioritise projects I use: I will put projects I use and already know first.
- Follow the LLM guidelines: I will follow each project's policy, disclose where required, and be able to explain all of the code I submit.
- No rush to merge: I will be patient and kind, and respect the maintainer's decision.
- Respect volunteers: I will be mindful of maintainers' workload and avoid adding to burnout.

Only one of the eight is about LLMs, and all you commit to there is following the project's own policy. The other seven are things I could have told a 24 Pull Requests participant in 2012. Generated PRs multiplied the volume this year, but people were claiming issues and then going silent, or sending typo fixes for the contribution graph, long before that.

### Signing

Some maintainers have tried [vouching](https://github.com/mitchellh/vouch) this year, where somebody already inside a project has to endorse you before you can take part. That works well for an established community, but a newcomer has to find an endorser before sending anything. Anyone can read and sign the pledge, including someone about to open their first pull request, and a project can use both. When a signer breaks one of the commitments the maintainer can reply with a link to what that person agreed to.

You can sign in with GitHub or with an email link, and add GitLab, Codeberg and Gitea.com profiles by putting a one-time code in your public profile. Signatures are public and email addresses are private, so a pseudonymous contributor can sign under their forge handle alone. Anyone can paste a profile URL into the [lookup page](https://contributorpledge.com/lookup) or call the [JSON API](https://contributorpledge.com/api) to see whether that person has signed. The pledge text is versioned and kept in [the repository](https://github.com/stewardshiplab/contributorpledge), where changes to the wording are proposed by pull request.

### Adoption

Maintainers adopt the pledge by adding a paragraph to their contributing guide that links to it and marks signing as encouraged or required. For GitHub repositories there is also an optional [GitHub App](https://contributorpledge.com/github-app) that adds a check to each pull request showing whether the author has signed. 24 Pull Requests keeps the guidelines from my pull request, and will require every participant to agree to them before taking part this year. Signing the Contributor Pledge is opt-in for contributors, unless a project they want to contribute to requires it.

Something we've not yet tackled is moderation: what happens when someone signs the pledge and then doesn't follow it. If you maintain a project and have ideas about how that should work, we'd love to hear them. Come and [open an issue](https://github.com/stewardshiplab/contributorpledge/issues) and tell us.

You can read and sign the pledge at [contributorpledge.com](https://contributorpledge.com). The site is open source, and both the code and the pledge text are in [stewardshiplab/contributorpledge](https://github.com/stewardshiplab/contributorpledge) on GitHub.