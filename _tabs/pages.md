---
title: Pages
layout: page
icon: far fa-copy
order: 7
description: Browse the pages and sections of Laith Yousif's website.
image: /assets/img/avatar.png
# All the Pages of the website
---

<ul>
{% assign pages = site.tabs | concat: site.pages | concat: site.documents | where_exp: "entry", "entry.collection == 'tabs' or entry.collection == 'pages'" | uniq | sort: "title" %}
{% for entry in pages %}
  <li><a href="{{ entry.url | relative_url }}">{{ entry.title | escape }}</a></li>
{% endfor %}
</ul>
