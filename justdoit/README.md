# JustDoIt · v0.3.0-beta

JustDoIt helps students find competitions and manage a personal registration list. Names and lists are saved on the device. The catalogue contains sample events and fees. Checkout confirms a demo order and clears the current student's list.

## Run the Android app

Use Flutter 3.47.9, an Android SDK, and a connected Android phone with USB debugging or an Android emulator. From the directory containing this file, run:

```sh
flutter pub get
flutter devices
flutter run
```

## Demo Day walkthrough

1. Enter **Alex** on the welcome screen and tap **Continue**. The greeting reads **Logged In: Alex**.
2. Tap **Add competition**, enter **School Science Fair**, choose **Science**, enter **25000**, and save. **My list** shows the competition and the rupiah fee.
3. Tap the pencil, rename the entry to **District Science Fair**, and save. Reopen the app and continue as Alex to see the saved entry again.
4. Tap the trash can beside the fair. The list count and total update. A free entry costs Rp 0.
5. In **Explore**, search for a catalogue competition and tap **Register**. In **My list**, tap **Checkout**. **Cancel** keeps the list and **Confirm** completes the demo order.
6. For the input check, submit spaces as the profile name or competition name. A SnackBar explains what is missing. Open the keyboard in the competition editor and scroll down to the fee and save button.

## Code

| File | Role |
| --- | --- |
| lib/main.dart | Starts Flutter and applies the app theme |
| lib/team_crud_template.dart | Six team settings, two-tier flow, competition model, catalogue and rupiah formatter |
| lib/screens/login_screen.dart | WelcomeScreen reads and saves the profile name |
| lib/screens/home_screen.dart | DashboardScreen handles search, registration and the add/edit form |
| lib/screens/cart_screen.dart | Displays the saved list, edit/delete buttons, total and checkout |
| lib/services/storage_helper.dart | SharedPreferences persistence, migration and CRUD |

The customization settings at the top of the template are `appTitle`, `itemNoun`, `inputHintText`, `itemIcon`, `themeColor`, and `itemCategories`. The `intl` package formats fees for the Indonesian locale.

## Check the beta

```sh
flutter analyze
flutter test
```
