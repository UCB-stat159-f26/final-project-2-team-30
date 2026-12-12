#!/usr/bin/env python3
"""Attach the shared notebook presentation layer to an already built MyST static site.
Run from the repository root after every myst build --html [--execute].
No analysis files, existing CSS, or R cells are changed by this script.
"""
from pathlib import Path
import os
import re
import shutil
import sys

root = Path(__file__).resolve().parents[2]
site = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else root / '_build/html'
assets = root / 'website/assets'
notebooks = ('eda', 'notebook-temporal', 'notebook-geographic', 'notebook-category', 'notebook-stability')
missing = [slug for slug in notebooks if not (site / slug / 'index.html').is_file()]
if missing:
    raise SystemExit(f'Missing notebook HTML in {site}: {", ".join(missing)}. Run the MyST build first.')
for filename in ('notebook.css', 'notebook.js'):
    shutil.copyfile(assets / filename, site / filename)
count = 0
for page in site.rglob('*.html'):
    content = page.read_text(encoding='utf-8')
    if not re.search(r'</head\s*>', content, re.I):
        continue
    content = re.sub(r'<!-- (?:part-c|shared-notebook)-enhancement:start -->.*?<!-- (?:part-c|shared-notebook)-enhancement:end -->', '', content, flags=re.S)
    css = os.path.relpath(site / 'notebook.css', page.parent).replace(os.sep, '/')
    js = os.path.relpath(site / 'notebook.js', page.parent).replace(os.sep, '/')
    addition = (f'<!-- shared-notebook-enhancement:start -->\n<link rel="stylesheet" href="{css}">\n'
                f'<script defer src="{js}"></script>\n<!-- shared-notebook-enhancement:end -->\n')
    content = re.sub(r'</head\s*>', lambda m: addition + m.group(), content, count=1, flags=re.I)
    page.write_text(content, encoding='utf-8')
    count += 1
print(f'Attached shared notebook presentation enhancement to {count} HTML files.')
