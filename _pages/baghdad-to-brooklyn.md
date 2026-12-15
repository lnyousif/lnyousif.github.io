---
title: Baghdad to Brooklyn
layout: base
icon: fas fa-book
order: 4
description: Baghdad to Brooklyn — An Ordinary Journey Through Extraordinary Times. Laith Yousif's memoir of Baghdad, Dubai and New York. Out now, a Kirkus Reviews "Get It" pick.
image: /assets/img/book-cover.jpg
---

{% assign book_cover = site.static_files | where: 'path', '/assets/img/book-cover.jpg' | first %}

<link rel="stylesheet" href="{{ '/assets/css/author-home.css' | relative_url }}" />

<article class="ly-home ly-bookpage landing memoir">
  <div class="opening">
    <div>
      <p class="kicker">A memoir by Laith Yousif</p>
      <h1>Baghdad <i>to</i> Brooklyn</h1>
      <p class="ly-book__sub">An Ordinary Journey Through Extraordinary Times</p>

      <p class="ly-hook">
        I left Baghdad to get away from buildings getting blown up. I moved to
        New York. My first job was in the World Trade Center. Then 9/11 happened.
      </p>

      <div class="ly-cta">
        <a class="ly-btn ly-btn--primary" href="{{ '/buy/' | relative_url }}">
          Choose a retailer &rarr;
        </a>
        <a class="ly-btn ly-btn--ghost" href="{{ '/excerpt/' | relative_url }}">Read an excerpt</a>
      </div>
    </div>

    {% if book_cover %}
      <div class="ly-cover">
        <img src="{{ '/assets/img/book-cover.jpg' | relative_url }}"
             alt="Cover of Baghdad to Brooklyn, a memoir by Laith Yousif"
             width="400" height="600" />
      </div>
    {% endif %}
  </div>

  <div class="recognition">
    {% include book-bestseller.html %}
    <a class="review-link" href="https://www.kirkusreviews.com/book-reviews/laith-yousif/baghdad-to-brooklyn/" target="_blank" rel="noopener noreferrer">
      <strong>“Get It”</strong> Kirkus Reviews &rarr;
    </a>
  </div>
  <p class="ly-synopsis">
    A boy grows up in Al-Dora, in a house his father built by working for free.
    A young engineer leaves Iraq in 1998 with a borrowed $700 and a passport
    someone else is holding. A new New Yorker walks into the World Trade Center
    on March 26, 2001. <i>Baghdad to Brooklyn</i> is the story of what happened
    next, and the ten years of waiting that followed.
  </p>

  <!-- The long-form material lives on the city hubs, not on this page. -->
  <section class="ly-section">
    <div class="ly-section__head">
      <h2>Three cities, one story</h2>
      <span class="ly-lbl">Read on</span>
    </div>
    <div class="ly-doors">
      <a class="ly-door" href="{{ '/baghdad/' | relative_url }}">
        <span class="ly-door__city">Baghdad</span>
        <span class="ly-door__years">1972&ndash;1998</span>
        <span class="ly-door__go">Enter Baghdad &rarr;</span>
      </a>
      <a class="ly-door" href="{{ '/dubai/' | relative_url }}">
        <span class="ly-door__city">Dubai</span>
        <span class="ly-door__years">1998&ndash;2001</span>
        <span class="ly-door__go">Enter Dubai &rarr;</span>
      </a>
      <a class="ly-door" href="{{ '/new-york/' | relative_url }}">
        <span class="ly-door__city">New York</span>
        <span class="ly-door__years">2001&ndash;present</span>
        <span class="ly-door__go">Enter New York &rarr;</span>
      </a>
    </div>
  </section>

  <section class="ly-section" id="excerpt">
    <div class="ly-section__head">
      <h2>Excerpt</h2>
      <span class="ly-lbl">Read</span>
    </div>
    <a class="ly-teaser" href="{{ '/excerpt/' | relative_url }}">
      <span class="ly-teaser__title">The FBI Comes to Weehawken</span>
      <span class="ly-teaser__meta">New Jersey, 2003</span>
      <p>
        His contract gone, his visa expired, his asylum application sitting in a
        drawer somewhere in the Department of Homeland Security &mdash; and then
        the phone rings with what sounds like a job.
      </p>
      <span class="ly-teaser__go">Read the excerpt &rarr;</span>
    </a>
  </section>

  <section class="ly-section" id="interview">
    <div class="ly-section__head">
      <h2>On the air</h2>
      <span class="ly-lbl">Watch</span>
    </div>
    <a class="ly-teaser" href="{{ '/media/' | relative_url }}#talk-world-radio">
      <span class="ly-teaser__title">Talk World Radio with David Swanson</span>
      <span class="ly-teaser__meta">16 November 2026 &middot; 29 min</span>
      <p>David invited me to talk about <i>Baghdad to Brooklyn</i>. If you’re wondering what the author sounds like, here’s your chance before you commit to reading the whole book in his voice.</p>
      <span class="ly-teaser__go">Watch the interview &rarr;</span>
    </a>
  </section>

  <section class="ly-section">
    <div class="ly-section__head">
      <h2>The details</h2>
      <span class="ly-lbl">Publication</span>
    </div>
    <dl class="ly-facts">
      <div><dt>Publisher</dt><dd>Manhattan Book Group</dd></div>
      <div><dt>Published</dt><dd>September 2026</dd></div>
      <div><dt>ISBN</dt><dd>979-8950391057</dd></div>
      <div><dt>ASIN</dt><dd>B0HHG9M6J1</dd></div>
      <div><dt>Editions</dt><dd>Print now &middot; eBook and audiobook to come</dd></div>
    </dl>
    <p class="ly-muted-note">
      Behind the book: the <a href="{{ '/pages/fbtny/' | relative_url }}">blog that became its first draft</a>,
      and <a href="{{ '/categories/baghdad-to-brooklyn/' | relative_url }}">posts from the writing years</a>.
    </p>
  </section>

  <section class="ly-section ly-close" id="press">
    <div class="ly-section__head">
      <h2>For press &amp; media</h2>
      <span class="ly-lbl">Contact</span>
    </div>
    <p class="ly-close__body">
      The press kit has the bio, three story angles, book details, interview
      availability and a downloadable one-sheet.
    </p>
    <dl class="ly-press__contact">
      <dt>Press contact</dt>
      <dd><a href="mailto:Dina@LaithYousif.com?subject=Press%20enquiry%20%E2%80%94%20Baghdad%20to%20Brooklyn">Dina@LaithYousif.com</a></dd>
    </dl>
    <div class="ly-press__links">
      <a class="ly-btn ly-btn--primary" href="{{ '/press/' | relative_url }}">Press kit &rarr;</a>
      <a class="ly-btn ly-btn--ghost" href="{{ '/press/Baghdad_to_Brooklyn_Anniversary_One_Sheet.pdf' | relative_url }}">
        <i class="fas fa-file-pdf" aria-hidden="true"></i> One-sheet (PDF)
      </a>
    </div>
  </section>
</article>
