# Hangouts

My take-home for PRAiGO. It has a feed of campus hangouts starting in the next few hours, a screen to start one, and join/leave with the spots count updating as you tap.

Flutter + Riverpod. Everything is saved on the device, there is no backend.

## Run it

Needs Flutter 3.47 or newer (Dart 3.13).


flutter pub get
flutter run

I only committed the Android runner. For iOS, run `flutter create --platforms=ios .` once and then `flutter run`.

On first launch the app loads some sample hangouts with start times relative to now, so the feed is never empty. One of them is full and one has a single spot left, so you can try both cases straight away. There is no sign-in, the app runs as one fixed student.

```bash
flutter test      # 38 tests
flutter analyze
```

## What's in it

- **Feed**: hangouts starting in the next 6 hours, soonest first. Each card has the title, place, start time ("in 20 min" plus the clock time), the host, how many are going and how many spots are left. The times count down while the screen is open, and a hangout drops off the feed once it starts. Pull to refresh works.
- **Start a hangout**: title, place, start time and number of people. For the time there are quick presets (15 min, 30 min, 1 hr, 2 hr) and a time picker if you want something else.
- **Join and leave**: one tap on the card. The count and the button change immediately. A full hangout shows a disabled "Full" button, and the rule is checked again when the join is saved.
- Layout is one column on phones, two on tablets and landscape, three on wide screens.

## Code structure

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

I used MVVM: view → view model → repository. Views only read providers and call view model methods. The view model is an `AsyncNotifier<List<Hangout>>`. The repository is an interface, so local storage can be swapped for Supabase later without changing the layers above it.

### Join logic

The rules are in two methods on the model, `Hangout.join` and `Hangout.leave`. They either return a new hangout or throw a `HangoutException` with the reason (full, already in, already started, host can't leave).

These get called in two places:

1. **View model.** It updates the list first and saves after, which is why the count moves as soon as you tap. If the rule rejects the change, nothing is updated or saved. If the save fails, only that hangout is put back. A second tap on the same card while the save is still running is ignored.
2. **Repository.** It runs the same method again on the saved copy, not on what the screen had. On a single device both will always agree. With a real backend they won't always (two people tapping the last spot), and this is the check that refuses the second person.

### State

- `hangoutsViewModelProvider` holds everything that has been fetched.
- `nowProvider` ticks every 30 seconds.
- `upcomingHangoutsProvider` combines these two into what the feed shows: not started yet and within the next 6 hours.

The clock, the current user and the repository are all providers, so in tests I replace them with fixed values.

### Tests

- `hangout_model_test.dart`: join and leave rules, and validation of the create form.
- `hangouts_view_model_test.dart`: spots change before the save finishes, a full hangout can't be joined, a refused save is undone, a double tap is ignored, and the feed window.
- `local_hangouts_repository_test.dart`: joins survive a restart, the saved copy decides who gets the last spot, started hangouts drop out.
- `hangouts_view_test.dart`: join and leave on the card, the disabled Full button, posting a hangout, and the feed and form at five screen sizes (small phone with large text up to desktop).

### Shortcuts I took

- **No Supabase.** I skipped the bonus. `LocalHangoutsRepository` keeps JSON in SharedPreferences. I added a 350 ms delay to each call so you can actually see the loading state and the instant update. A Supabase version would implement `HangoutsRepository`. The join would need to be a single database function that checks the count and inserts in one step, and the feed would subscribe to changes instead of pulling.
- **Rollback just restores the old copy.** With a server, a refused join means my copy was stale, so I would refetch that hangout instead.
- **Sample data comes back** whenever nothing saved is still upcoming. That's fine for a demo but wrong for a real app.
- **Manrope is fetched by `google_fonts`** on first launch. Offline, the app falls back to the system font. I'd bundle the font before shipping.

## What I'd improve in the UI/UX

I didn't spend much time on the UI/UX. The brief was mostly about structure, state and the join logic, so that is where my time went. The screens are clean but plain. If I continued with this, these are the things I'd pick up:

- **Avatars or characters for users.** Give every student a small character, so a card shows faces instead of only "3 going".
- **A more Gen-Z look.** Right now it's a safe theme with Manrope. For a college crowd I'd use bolder colours, a more playful font and a small animation when you join.
- **Add to Google Calendar** after joining, so the hangout doesn't get forgotten.
- **Friends.** Add friends and see which hangouts they are joining.
- **Invites.** Share a hangout link on WhatsApp or Instagram, or invite specific friends directly.
- Smaller things like a reminder before the start and a map pin for the place.
- and many more such things.

## Product note

**Who the first screen is for.** A student who has a free hour right now and doesn't want to spend it alone. So I built the feed for the person joining, not the host. That's why it is sorted by what starts soonest and the time says "in 20 min", since that's what you actually check before deciding. A card tells you what, where, how soon and whether there's room, and you can join from the feed itself without opening a detail screen. Hosting comes second, but it still needs to be quick, so the form has only four inputs and the time is a preset.

**What I left out on purpose.**

- Sign-in and profiles. The app runs as one student.
- Who else is going. A real version needs names and faces(awatars), because "3 going" means a lot more when one of them is your friend. With mock users it would only be decoration.
- Chat, comments and a detail screen.
- Categories, search, filters and a map. A campus is small, and in the first week the feed will be short enough to just scroll.
- Notifications, editing or cancelling a hangout, and a waitlist.

**One number I'd watch in the first week:** how many hangouts get at least one join before they start, as a share of all hangouts posted. The host is the one taking the social risk. If nobody joins, that person is sitting alone at the canteen, and they probably won't post again. If hosts stop posting, the feed is empty and nobody has a reason to open the app. Installs and daily opens could look fine while this is going badly. It's also easy to track from day one, one row per hangout.

**Biggest risk: no-shows.** Joining is one tap, so "5 of 5 going" might mean only two people actually turn up, and meanwhile others saw "Full" and went somewhere else. The feed depends on the spots count being true. If students stop believing it, they stop using the feed.

The one change I'd make is a "Still coming?" check around ten minutes before the start, confirmed with one tap. Any spot not confirmed by the start time goes back on the feed, and the host sees the confirmed count instead of the joined count. I wouldn't add ratings or penalties yet. I picked no-shows over safety because safety has a decent starting answer on a campus (college email sign-in, meeting in public places), while no-shows don't get solved unless the product does something about them.
