"""Offline checks for the curated buying page. Run: python -m unittest discover -s tests."""
import os
import unittest
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parents[1]


class Page(HTMLParser):
    def __init__(self, text):
        super().__init__()
        self.elements = []
        self.retailer_groups = {}
        self.links = []
        self._link = None
        self._retailer_group = None
        self._retailer_link = None
        self.feed(text)

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        self.elements.append((tag, attrs))
        if tag == 'a' and 'href' in attrs:
            self._link = [attrs, []]
        if tag == 'ul' and 'retailers' in attrs.get('class', '').split():
            self._retailer_group = attrs.get('aria-labelledby')
            self.retailer_groups[self._retailer_group] = []
        elif tag == 'a' and self._retailer_group:
            self._retailer_link = [attrs['href'], []]

    def handle_data(self, data):
        if self._link is not None:
            self._link[1].append(data)
        if self._retailer_link is not None:
            self._retailer_link[1].append(data)

    def handle_endtag(self, tag):
        if tag == 'a' and self._link is not None:
            attrs, chunks = self._link
            self.links.append((attrs, ' '.join(''.join(chunks).split())))
            self._link = None
        if tag == 'a' and self._retailer_link is not None:
            href, chunks = self._retailer_link
            label = ' '.join(chunk.strip() for chunk in chunks if chunk.strip())
            self.retailer_groups[self._retailer_group].append((href, label))
            self._retailer_link = None
        elif tag == 'ul':
            self._retailer_group = None


class BookBuyTest(unittest.TestCase):
    def setUp(self):
        self.text = (ROOT / 'buy/index.html').read_text()
        self.page = Page(self.text)

    def test_identifies_correct_book_and_format(self):
        for value in ['Baghdad to Brooklyn', 'An Ordinary Journey Through Extraordinary Times',
                      'Laith Yousif', '9798950391057', 'Paperback', 'Manhattan Book Group']:
            self.assertIn(value, self.text)
        self.assertNotIn('Kindle', self.text)
        self.assertNotIn('Audiobook', self.text)

    def test_exact_curated_retailers_only_approved_affiliate(self):
        links = [attrs['href'] for tag, attrs in self.page.elements if tag == 'a']
        external = [u for u in links if u.startswith('https:') and 'laithyousif.com' not in u]
        expected = {
            'https://www.amazon.com/dp/B0HHG9M6J1',
            'https://www.thriftbooks.com/w/baghdad-to-brooklyn-an-ordinary-journey-through-extraordinary-times_laith-yousif/60282703/',
            'https://tertulia.com/book/baghdad-to-brooklyn-an-ordinary-journey-through-extraordinary-times-laith-yousif/9798950391057',
            'https://bookshop.org/p/books/baghdad-to-brooklyn-an-ordinary-journey-through-extraordinary-times/41c05881e6202131?aid=116756&ean=9798950391057&listref=swana-books',
            'https://www.lafeltrinelli.it/baghdad-to-brooklyn-ordinary-journey-libro-inglese-laith-yousif/e/9798950391057',
            'https://preigu.de/buecher/baghdad-to-brooklyn/136459812',
            'https://www.orellfuessli.ch/shop/home/artikeldetails/A1081550450',
        }
        self.assertEqual(len(external), len(expected))
        self.assertEqual(set(external), expected)
        self.assertTrue(all(not urlparse(u).fragment for u in external))
        self.assertEqual([urlparse(u).query for u in external if urlparse(u).query],
                         ['aid=116756&ean=9798950391057&listref=swana-books'])
        affiliate = [attrs for attrs, _ in self.page.links if urlparse(attrs['href']).netloc == 'bookshop.org']
        self.assertEqual(len(affiliate), 1)
        self.assertEqual(affiliate[0].get('rel'), 'sponsored')
        self.assertIn('Purchases through RAWI’s Bookshop.org affiliate link support independent booksellers and RAWI’s literary programs.', self.text)

    def test_retailer_groups_have_named_lists_and_explicit_countries(self):
        groups = self.page.retailer_groups
        self.assertEqual(list(groups), ['retailers-us', 'retailers-europe'])
        for group in groups:
            self.assertIn(('h3', {'id': group}), self.page.elements)
        self.assertIn('<h3 id="retailers-us">United States</h3>', self.text)
        self.assertIn('<h3 id="retailers-europe">Europe</h3>', self.text)
        self.assertEqual(
            [(urlparse(url).netloc, label) for url, label in groups['retailers-us']],
            [('www.amazon.com', 'Amazon View paperback →'),
             ('www.thriftbooks.com', 'ThriftBooks View paperback →'),
             ('tertulia.com', 'Tertulia View paperback →'),
             ('bookshop.org', 'Bookshop.org via RAWI View paperback →')],
        )
        self.assertEqual(
            [(urlparse(url).netloc, label) for url, label in groups['retailers-europe']],
            [('www.lafeltrinelli.it', 'Feltrinelli (Italy) View English paperback →'),
             ('preigu.de', 'preigu (Germany) View English paperback →'),
             ('www.orellfuessli.ch', 'Orell Füssli (Switzerland) View English paperback →')],
        )

    def test_retailers_leave_price_delivery_and_availability_to_sellers(self):
        self.assertIn('Check the retailer for current price, delivery and availability in your country.', self.text)
        self.assertIn('Prefer your local bookstore? Ask whether they can order the paperback using the ISBN above.', self.text)
        self.assertIn('href="/excerpt/"', self.text)
        self.assertNotIn('In stock', self.text)
        self.assertNotIn('€', self.text)

    def test_accessible_structure_and_no_script_requirement(self):
        tags = [tag for tag, _ in self.page.elements]
        self.assertEqual(tags.count('h1'), 1)
        self.assertEqual(tags.count('main'), 1)
        self.assertNotIn('script', tags)
        self.assertIn(('html', {'lang': 'en'}), self.page.elements)
        self.assertIn('href="#book"', self.text)
        self.assertIn('id="book"', self.text)
        for tag, attrs in self.page.elements:
            if tag == 'img':
                self.assertTrue(attrs.get('alt'))
                self.assertTrue((ROOT / attrs['src'].lstrip('/')).exists())

    def test_share_url_metadata_and_local_assets(self):
        self.assertIn('rel="canonical" href="https://www.laithyousif.com/buy/"', self.text)
        self.assertIn('name="viewport"', self.text)
        self.assertTrue((ROOT / 'assets/css/book-buy.css').exists())
        css = (ROOT / 'assets/css/book-buy.css').read_text()
        self.assertIn('@media (max-width: 600px)', css)
        self.assertIn(':focus-visible', css)

    def test_entry_points_and_evergreen_ctas(self):
        home = (ROOT / 'index.html').read_text()
        press = (ROOT / 'press/index.html').read_text()
        self.assertIn("'/buy/' | relative_url", home)
        self.assertEqual(press.count('href="/buy/"'), 2)
        self.assertNotIn('especially around the 25th anniversary', home)
        self.assertNotIn('Press resources for the 25th anniversary', press)
        self.assertNotIn('https://a.co/d/01NEp0rj', press)

    # Source and published paths for the five older purchase links.
    ENTRY_POINTS = (
        ('_pages/baghdad-to-brooklyn.md', 'pages/baghdad-to-brooklyn/index.html', 1),
        ('excerpt.html', 'excerpt/index.html', 1),
        ('_posts/btob/2026/2026-04-26-announcing-baghdad-to-brooklyn.md',
         'posts/announcing-baghdad-to-brooklyn/index.html', 1),
        ('_posts/btob/2026/2026-07-24-baghdad-to-brooklyn-release-date.md',
         'posts/baghdad-to-brooklyn-release-date/index.html', 2),
    )

    def test_older_purchase_ctas_use_retailer_choice(self):
        target = "{{ '/buy/' | relative_url }}"
        for source, _, count in self.ENTRY_POINTS:
            with self.subTest(source=source):
                text = (ROOT / source).read_text()
                self.assertEqual(text.count(target), count)
                self.assertEqual(text.lower().count('choose a retailer'), count)
                self.assertNotIn('https://a.co/d/01NEp0rj', text)
                self.assertNotIn('amazon_url', text)
                self.assertNotIn('https://www.amazon.com/dp/B0HHG9M6J1', text)

    @unittest.skipUnless(os.getenv('BOOK_BUY_RENDERED_ROOT'), 'run after Jekyll build')
    def test_rendered_older_purchase_ctas_reach_existing_page(self):
        site = ROOT / os.environ['BOOK_BUY_RENDERED_ROOT']
        landing = Page((site / 'buy/index.html').read_text())
        self.assertEqual(sum(len(group) for group in landing.retailer_groups.values()), 7)
        for _, output, count in self.ENTRY_POINTS:
            with self.subTest(output=output):
                page = Page((site / output).read_text())
                # Related-post preview cards may quote another article's CTA
                # in the summary, but only the exact CTA labels are links to buy.
                labels = {'choose a retailer', 'baghdad to brooklyn: choose a retailer'}
                ctas = [(attrs, label) for attrs, label in page.links
                        if label.lower().removesuffix(' →') in labels]
                self.assertEqual(len(ctas), count)
                for attrs, _ in ctas:
                    self.assertEqual(attrs['href'], '/buy/')
                    self.assertNotEqual(attrs.get('target'), '_blank')


if __name__ == '__main__':
    unittest.main()
