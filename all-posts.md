---
title: All posts
description: Every post on this site, covering software development and travel.
permalink: /all-posts/
layout: page
---

<ul>
  {% for post in site.posts %}
  <li>
    <a href="{{ post.url | relative_url }}">{{ post.title }}</a>
  </li>
  {% endfor %}
</ul>
