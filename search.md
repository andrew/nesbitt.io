---
layout: page
title: Search
permalink: /search/
description: Search articles about package management, software supply chain security, and open source infrastructure.
---

<input type="search" id="search-input" aria-label="Search posts" placeholder="Search posts..." autocomplete="off" autocorrect="off" autocapitalize="off" spellcheck="false">

<div id="search-tags">
{% for tag in site.data.stats.tags limit:15 %}<a href="/tags/{{ tag.name | slugify }}/" class="search-tag">{{ tag.name }}</a> {% endfor %}
</div>

<div id="search-count" role="status"></div>
<ul id="search-results" class="post-list"></ul>

<script src="/search.js"></script>
