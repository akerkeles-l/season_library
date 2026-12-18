# 4. Defense script (about 4 minutes, roughly 600 words)

Adjust anything that does not match what you actually built and tested. Stage directions are in brackets.

**Opening (30 s)**
Good morning. My project is Season Library, a cozy book-discovery app where you choose a book by mood instead of scrolling a giant catalogue. It combines three parts of the course: my Capstone Milestone 1, the Lab 5 adaptive item detail screen, and the Lab 6 registration form.

**Discover screen (50 s)** [show the app]
The home screen has search, five mood collections, genre filters, a featured carousel and the Seasonal Collections cards. Everything is a StatefulWidget: when I type, pick a mood or a genre, `setState` re-runs the filter and the list updates. [type "fox", then tap a mood and a genre] The three filters combine, and if nothing matches the user sees a friendly empty state and a Clear button.

**Seasons (45 s)** [tap Winter, Spring, Summer, then back to Autumn]
Season Library is now a seasonal library. Four collections: Autumn, Winter, Spring and Summer. The user chooses a season manually with these buttons; nothing changes by the calendar, and Autumn is the default so the approved design stays as it was. Each season has its own palette, a short introduction, its own moods and curated books: quiet mysteries for Winter, poetry and renewal for Spring, travel and coming-of-age for Summer. Technically, the season is one `enum`, and each one has a `SeasonPalette` stored in the theme as a `ThemeExtension`. Widgets read colours with `context.palette`, so one change in `main.dart` re-themes the whole app, including the details screen.

**Lab 7 navigation (45 s)** [switch tabs, open a book, press Back, then open again and use the AppBar arrow]
Lab 7 asks for bottom navigation and detail navigation. The three tabs are in a `NavigationBar` with an `IndexedStack`, so each tab keeps its state. Tapping a book calls `Navigator.push` with a `MaterialPageRoute` and passes the whole `Book` object, not just the title. The details screen has two ways back: the standard AppBar arrow and a visible Back button; both call `Navigator.pop`, and Discover comes back exactly as I left it.

**Lab 8 (60 s)** [scroll to Seasonal Collections, open Winter, switch List/Grid, refresh, then My Shelf]
Lab 8 is about lists, grids and gestures. The four season cards open ONE reusable `CatalogScreen` that receives the season and filters the master book list, so seasons never mix. The list is a `ListView.separated` and the grid a `GridView.builder`, both lazy: only visible items are built. Refresh works by pulling down (`RefreshIndicator`) and also with an AppBar button, because a mouse in Chrome cannot always pull; both run the same `_refresh` method with a simulated delay, then show "Catalog updated". On My Shelf each book is wrapped in `Dismissible` with a `ValueKey` of its id: swiping right to left shows the red Delete background, removes the book from the shelf data, and the SnackBar offers UNDO. The lists are filtered from the master list, so an undone book returns to the same position, and removing it from the shelf never removes it from the catalog. When the shelf is empty, "Browse Books" takes the user back to Discover.

**Details screen, Lab 5 (60 s)** [open a book]
This is the adaptive detail screen. A Stack puts the ribbon, the rating and the back and favorite buttons on top of the cover. The tags are in a Wrap so they flow onto new lines. A LayoutBuilder switches between one column on phones and two columns on wide screens. [resize the browser if you can] The sticky bottom bar uses the Scaffold's bottomNavigationBar, and the Add to Cart button is inside an Expanded, as the lab requires.

One design decision: a discovery app does not really sell books. I did not drop the requirement. I kept the literal Add to Cart button and made it an honest demo cart, visible in My Shelf, with a note that there is no payment.

**Registration, Lab 6 (60 s)** [open Profile, Create account]
The form uses a GlobalKey of FormState. Each field has a validator that returns an error message or null. The password is obscured with a toggle, and confirm password compares with the first field. The terms checkbox is a FormField, so `validate()` checks it too. [submit empty to show errors, then valid] On valid submit the data is printed to the console, except the password, because logging secrets is bad practice. Then a dialog and a SnackBar confirm success, and the Profile screen shows the details.

**My Shelf (20 s)**
Saved books, Want to Read, Reading, Finished and the demo cart are filters over the same state. Changes made on the Details screen appear here because state lives in one place, AppShell.

**Architecture and honesty (30 s)**
The code is split into models, data, theme, utils, widgets and screens. Data comes through a BookRepository interface, so I can later swap the local sample data for a REST API or database. State sits in AppShell so it can later move into BLoC. I did not build those yet, on purpose.

All books, prices, ratings and reviews are invented sample data, and the app says so. Nothing is saved after restart, and registration is local only: there is no real account system.

**Limitations and next steps (20 s)**
Next steps: persistence, a real API, real authentication, BLoC, and real cover images. [Only say how you tested if you did: "I tested on ... and ran flutter test."]

**Closing (10 s)**
Thank you. I am happy to take questions.

## Questions to prepare for
* *Why setState and not BLoC?* The brief and the course stage call for setState; the structure makes the move to BLoC easy.
* *Why FormField for the terms checkbox?* Only FormFields take part in `validate()`.
* *Why don't you print the password?* Security habit.
* *What if an image is missing?* `errorBuilder` shows the generated cover.
* *Why IndexedStack?* To keep search and filter state between tabs.
