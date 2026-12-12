---
layout: page
title: Package Managers
permalink: /package-managers/
description: Posts about package management, dependency resolution, and software supply chain.
---

{%- assign pm_posts_all = site.posts | where_exp: "post", "post.tags contains 'package-managers'" -%}
<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@type": "CollectionPage",
  "author": { "@id": {{ site.author.id | jsonify }} },
  "name": "{{ page.title }}",
  "description": "{{ page.description }}",
  "url": "{{ page.url | absolute_url }}",
  "isPartOf": {
    "@type": "Blog",
    "name": "{{ site.title }}",
    "url": "{{ site.url }}"
  },
  "mainEntity": {
    "@type": "ItemList",
    "numberOfItems": {{ pm_posts_all.size }},
    "itemListElement": [
      {%- for post in pm_posts_all -%}
      {
        "@type": "ListItem",
        "position": {{ forloop.index }},
        "url": "{{ post.url | absolute_url }}"
      }{%- unless forloop.last -%},{%- endunless -%}
      {%- endfor -%}
    ]
  }
}
</script>

<p>My writing, tools and datasets on package managers and registries.</p>

<nav class="page-chips" aria-label="Sections">
  <a class="page-chip" href="#reference">Reference</a>
  <a class="page-chip" href="#ideas">Ideas</a>
  <a class="page-chip" href="#deep-dives">Deep dives</a>
  <a class="page-chip" href="#tools">Tools</a>
  <a class="page-chip" href="#security">Security</a>
  <a class="page-chip" href="#satire">Satire</a>
  <a class="page-chip" href="#weekly">Weekly</a>
  <a class="page-chip" href="#everything-else">Everything else</a>
</nav>

{%- assign pm_posts = site.posts | where_exp: "post", "post.tags contains 'package-managers'" -%}

<h3 id="reference">Reference</h3>

{%- assign reference_posts = pm_posts | where_exp: "post", "post.tags contains 'reference'" | sort: "title" -%}
<section class="posts">
<div class="post-item">
  <a class="post-link" href="/package-manager-matrix/">Package manager matrix</a>
  <span class="post-description">Which package managers can install each other?</span>
</div>
<div class="post-item">
  <a class="post-link" href="/data/package-manager-clients.csv">Package manager clients (CSV)</a>
  <span class="post-description">Dependency resolution, lockfiles, build hooks and manifest formats</span>
</div>
<div class="post-item">
  <a class="post-link" href="/data/package-registries.csv">Package registries (CSV)</a>
  <span class="post-description">How registries handle namespaces, package review, version retention and mirroring</span>
</div>
<div class="post-item">
  <a class="post-link" href="/package-manager-threat-model/">Package manager threat model</a>
  <span class="post-description">A checklist for auditing clients and registries</span>
</div>
{%- for post in reference_posts -%}
<div class="post-item">
  <a class="post-link" href="{{ post.url | relative_url }}">{{ post.title | escape }}</a>
  {%- if post.description -%}
  <span class="post-description"> — {{ post.description }}</span>
  {%- endif -%}
</div>
{%- endfor -%}
</section>

<h3 id="ideas">Ideas</h3>

{%- assign idea_posts = pm_posts | where_exp: "post", "post.tags contains 'idea'" | sort: "title" -%}
<section class="posts">
{%- for post in idea_posts -%}
<div class="post-item">
  <a class="post-link" href="{{ post.url | relative_url }}">{{ post.title | escape }}</a>
  {%- if post.description -%}
  <span class="post-description"> — {{ post.description }}</span>
  {%- endif -%}
</div>
{%- endfor -%}
</section>

<h3 id="deep-dives">Deep dives</h3>

{%- assign deepdive_posts = pm_posts | where_exp: "post", "post.tags contains 'deep-dive'" | sort: "title" -%}
<section class="posts">
{%- for post in deepdive_posts -%}
<div class="post-item">
  <a class="post-link" href="{{ post.url | relative_url }}">{{ post.title | escape }}</a>
  {%- if post.description -%}
  <span class="post-description"> — {{ post.description }}</span>
  {%- endif -%}
</div>
{%- endfor -%}
</section>

<h3 id="tools">Tools</h3>

{%- assign tools_posts = pm_posts | where_exp: "post", "post.tags contains 'tools'" | sort: "title" -%}
<section class="posts">
<div class="post-item">
  <a class="post-link" href="/mindmap/">Software, data and connections</a>
  <span class="post-description">How data flows between my projects at ecosyste.ms, git-pkgs and Alpha-Omega</span>
</div>
{%- for post in tools_posts -%}
<div class="post-item">
  <a class="post-link" href="{{ post.url | relative_url }}">{{ post.title | escape }}</a>
  {%- if post.description -%}
  <span class="post-description"> — {{ post.description }}</span>
  {%- endif -%}
</div>
{%- endfor -%}
</section>

<h3 id="security">Security</h3>

{%- assign security_posts = pm_posts | where_exp: "post", "post.tags contains 'security'" | sort: "title" -%}
<section class="posts">
{%- for post in security_posts -%}
<div class="post-item">
  <a class="post-link" href="{{ post.url | relative_url }}">{{ post.title | escape }}</a>
  {%- if post.description -%}
  <span class="post-description"> — {{ post.description }}</span>
  {%- endif -%}
</div>
{%- endfor -%}
</section>

<h3 id="satire">Satire</h3>

{%- assign satire_posts = pm_posts | where_exp: "post", "post.tags contains 'satire'" | sort: "title" -%}
<section class="posts">
{%- for post in satire_posts -%}
<div class="post-item">
  <a class="post-link" href="{{ post.url | relative_url }}">{{ post.title | escape }}</a>
  {%- if post.description -%}
  <span class="post-description"> — {{ post.description }}</span>
  {%- endif -%}
</div>
{%- endfor -%}
</section>

<h3 id="weekly">Weekly roundups</h3>

{%- assign weekly_posts = pm_posts | where_exp: "post", "post.tags contains 'weekly'" -%}
<section class="posts">
{%- for post in weekly_posts -%}
<div class="post-item">
  <a class="post-link" href="{{ post.url | relative_url }}">{{ post.date | date: "%-d %B %Y" }}</a>
</div>
{%- endfor -%}
</section>

<h3 id="everything-else">Everything else</h3>

{%- assign categorized_posts = reference_posts | concat: deepdive_posts | concat: tools_posts | concat: security_posts | concat: satire_posts | concat: idea_posts | concat: weekly_posts | map: "url" -%}
{%- assign other_posts = pm_posts | sort: "title" -%}
<section class="posts">
{%- for post in other_posts -%}
{%- unless categorized_posts contains post.url -%}
<div class="post-item">
  <a class="post-link" href="{{ post.url | relative_url }}">{{ post.title | escape }}</a>
  {%- if post.description -%}
  <span class="post-description"> — {{ post.description }}</span>
  {%- endif -%}
</div>
{%- endunless -%}
{%- endfor -%}
</section>
