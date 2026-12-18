# 5. GitHub, README and submission checklist

## Before you push
- [ ] Project created with `flutter create autumn_pages` and files copied in (see doc 3)
- [ ] `flutter pub get` succeeds
- [ ] `flutter analyze` shows no errors (fix or note warnings)
- [ ] `flutter test` passes (I did not run it)
- [ ] App runs on an emulator or Chrome, and the manual checklist in doc 3 is done
- [ ] No RenderFlex overflow stripes on a small phone, tablet width and large font
- [ ] Screenshots taken (Discover, Details narrow and wide, Registration with errors, Registration success, Shelf, Profile)
- [ ] Console output of a valid registration captured (screenshot or pasted text)
- [ ] Your name, student ID and course added to `README.md`

## GitHub
```
git init
git add .
git commit -m "Season Library: Final Project"
git branch -M main
git remote add origin https://github.com/<your-username>/autumn_pages.git
git push -u origin main
```
- [ ] `.gitignore` from `flutter create` is present (so `build/` is not uploaded)
- [ ] No secrets or personal data in the repo
- [ ] Repository is public, or shared with your instructor
- [ ] README has run instructions, screenshots and the honesty notes below
- [ ] Optional: tag a release (`git tag v1.0.0`)

## README must say (already in `README.md`, check it matches reality)
- Sample, fictional data; no real books, prices or ratings
- Local `setState` state only; nothing persists after restart
- Demo cart; no payments
- Registration is local; no real authentication
- Which parts you tested, and how

## Requirement self-check
- [ ] Lab 5: Stack overlay, rating, price/availability, Wrap tags, synopsis, reviews, sticky bar, Add to Cart inside Expanded
- [ ] Lab 6: 4 fields + terms (role selector removed on request), GlobalKey<FormState>, validators, obscured password, console output, success dialog/SnackBar
- [ ] Capstone: 5 screens, search, mood collections, genre filters, featured, popular, shelf, profile
- [ ] Seasons: all four selectable manually, Autumn default and unchanged, own intro/palette/books
- [ ] Lab 7: 3 persistent tabs, `Navigator.push` with the full `Book`, AppBar arrow and in-body Back both work, state preserved
- [ ] Conflicts explained (doc 1)

## Final submission
- [ ] Repository link (and ZIP if required)
- [ ] Report/slides with the requirements map and screenshots
- [ ] Defense rehearsed with a timer (3 to 5 minutes)

## LW8 check
- [ ] Discover: Featured picks still there; "Popular this season" is gone; **Seasonal Collections** shows 4 cards
- [ ] Each card opens a catalog with only that season's books (12 / 4 / 4 / 4) and its own colours
- [ ] Catalog: back arrow, title, description, book count, List/Grid switch (same books), no overflow in either view
- [ ] Pull-down refresh AND the AppBar refresh button: spinner, then "Catalog updated"; no new books appear
- [ ] Tapping a book opens details (both Back controls work) and returns to the same catalog
- [ ] My Shelf: swipe right-to-left shows red background with trash icon and "Delete"; SnackBar "Book removed from My Shelf" + UNDO restores the same position; the "..." menu still works
- [ ] The book is still in its seasonal catalog after being removed from My Shelf
- [ ] Empty Saved list shows "Your shelf is waiting!" and **Browse Books** opens Discover
- [ ] Earlier labs still work (seasons, Lab 7 tabs and details, registration)
- [ ] `docs/06_LW8_DEFENSE_QA_RU.md` read
