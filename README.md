# Hangouts

Take-home for PRAiGO: a feed of campus hangouts starting in the next few hours, a way to start one, and join/leave with live spots.

Built with Flutter and Riverpod. Data is stored on the device; there is no backend.

## Run it

Needs Flutter 3.47 or newer (Dart 3.13).

```bash
flutter pub get
flutter run
```

The repo has the Android runner only. For iOS, run `flutter create --platforms=ios .` once and then `flutter run`.

The first launch loads a set of sample hangouts with start times relative to now, so the feed always has something in it, including one full hangout and one with a single spot left. The app runs as one fixed student (there is no sign-in).

```bash
flutter test       # 38 tests
flutter analyze
```

## What's in it

- **Feed**: hangouts starting in the next 6 hours, soonest first. Each card shows the title, place, start time (as "in 20 min" and as a clock time), who is hosting, how many are going and how many spots are left. The labels count down while the screen is open and a hangout drops off when it starts. Pull to refresh.
- **Start a hangout**: title, place, start time and number of people. Start time is a row of presets (in 15 min, 30 min, 1 hr, 2 hr) with a time picker for anything else.
- **Join and leave**: one tap on the card. The spots count and the button change immediately. A full hangout shows a disabled "Full" button, and the rule is checked again when the join is saved.
- One column on phones, two on tablets and landscape phones, three on wide screens.

## How the code is laid out

```
lib/
  main.dart
  core/
    config/                  app-wide providers (storage, clock, current user)
    utils/
      custom_widgets/        CustomText, CustomAppBar, CustomAppButton, CustomTextField,
                             GlobalToast, GlobalSkeleton, navigation helpers
      helper_functions/      time formatting, breakpoints
      themes/                colours and theme
  screens/
    hangouts/
      model/                 Hangout, HangoutDraft, rules, exception
      hangouts_repo/         HangoutsRepository + the local implementation
      hangouts_viewModel/    Riverpod notifier and derived providers
      hangouts_view/         feed screen, create screen
      widgets/               card, grid, skeleton, form pieces
test/
```

It is MVVM: view → view model → repository. Views only read providers and call view model methods. The view model is an `AsyncNotifier<List<Hangout>>`. The repository is an interface, so the storage behind it can change without touching anything above.

### Join logic

The rules are two methods on the model, `Hangout.join` and `Hangout.leave`. They return a new hangout or throw a `HangoutException` that says why not: full, already in, already started, host can't leave.

Those methods are called in two places:

1. **The view model** applies the change to the list first and saves second. That is why the count moves the moment you tap. If the rule rejects the change, nothing is touched and nothing is saved. If the save fails, that one hangout goes back to how it was. A second tap on the same card while a save is in flight is ignored.
2. **The repository** applies the same method to the saved copy, not to what the screen had. On one device the two can't disagree. With a real backend they can (two people tapping the last spot), and this is where the second person gets refused.

### State

- `hangoutsViewModelProvider` holds everything that has been fetched.
- `nowProvider` ticks every 30 seconds.
- `upcomingHangoutsProvider` combines the two into what the feed shows: not started, within the next 6 hours.

The clock, the current user and the repository are all providers, so tests replace them with fixed values.

### Tests

- `hangout_model_test.dart`: the join and leave rules, and the create form's validation.
- `hangouts_view_model_test.dart`: spots change before the save finishes, a full hangout can't be joined, a refused save is undone, a double tap is ignored, the feed window.
- `local_hangouts_repository_test.dart`: joins survive a restart, the saved copy decides who gets the last spot, started hangouts drop out.
- `hangouts_view_test.dart`: join and leave on the card, the disabled Full button, posting a hangout, and the feed and form laid out at five screen sizes from a small phone with large text up to desktop.

### Shortcuts I took

- **No Supabase.** `LocalHangoutsRepository` keeps JSON in SharedPreferences and waits 350 ms per call so loading states and the instant update are visible. A Supabase version would implement `HangoutsRepository`. The join would have to be a single database function that checks the count and inserts in one step, and the feed would subscribe to changes instead of pulling.
- **Rollback restores the old copy.** With a server, a refused join means my copy was stale, so I would refetch that hangout instead.
- **Sample data comes back** whenever nothing saved is still upcoming. Good for a demo, wrong for a real app.
- **Manrope is fetched by `google_fonts`** on first launch. Offline, the app falls back to the system font. I would bundle the font before shipping.

## Product note

**Who the first screen is for.** A student who has a free hour right now and would rather not spend it alone. The joiner, not the host. That decided most of the feed: it is sorted by what starts soonest, the time reads "in 20 min" because that is how the decision gets made, and a card answers what, where, how soon and is there room without opening anything. Joining is one tap from the feed, with no detail screen in between. Hosting comes second but has to be quick, so the form is four inputs and the time is a preset.

**What I left out on purpose.**

- Sign-in and profiles. The app runs as one student.
- Who else is going. A real version needs names and faces, since "3 going" means much more when one of them is a friend. With mock users it would be decoration.
- Chat, comments and a hangout detail screen.
- Categories, search, filters and a map. A campus is small, and in week one the feed is short enough to read top to bottom.
- Notifications and reminders.
- Editing or cancelling a hangout, a host stepping down, and a waitlist for full hangouts.
- A backend and live updates across devices.

**One number for the first week: the share of hangouts that get at least one join before they start.** The host takes the social risk. A hangout nobody joins is someone sitting alone at the canteen, and that person does not post a second time. Hosts are the supply, and without posts the feed is empty and nobody else has a reason to open the app. Installs and daily opens can look healthy while this number shows the product is not working. It is also easy to measure from day one, with one row per hangout.

**Biggest risk: no-shows.** Joining costs one tap, so "5 of 5 going" can mean two people turn up, while others saw "Full" and went elsewhere. Spots left is the number the whole feed is built on. Once students stop believing it, they stop trusting the feed.

The one change I would make is a "Still coming?" check about ten minutes before the start. One tap confirms. A spot that is not confirmed by the start time goes back on the feed, and the host sees the confirmed count rather than the joined count. I would not add ratings or penalties yet. I picked no-shows over safety because safety has a reasonable starting answer on a campus (college email sign-in, public places), and no-shows have none unless the product does something about them.
