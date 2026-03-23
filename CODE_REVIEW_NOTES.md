# Code Review Notes - Social Media App

Use this when your professor asks you to explain the code.

---

## Project Structure

```
lib/
├── main.dart              → App entry, theme (colors, fonts)
├── config/
│   └── placeholders.dart   → All fake data (usernames, captions, image URLs)
├── api/
│   └── mock_api.dart      → Pretends to load data (no real server yet)
├── models/
│   └── post.dart          → Post data structure
├── screens/
│   ├── home_screen.dart   → Bottom nav bar, 5 tabs
│   ├── feed_screen.dart   → Main feed (stories + posts)
│   ├── placeholder_screens.dart → Empty Search/Add/Reels
│   ├── profiles_list_screen.dart → Profile tab: list of Marvel accounts
│   └── profile_detail_screen.dart → One account's profile (avatar, bio, stats, grid)
└── widgets/
    ├── stories_strip.dart       → Horizontal scroll of story circles
    ├── instagram_post_card.dart → One post (header, image/video, actions, caption)
    └── video_post_widget.dart   → Video player with play/pause
```

---

## What Each File Does

| File | Purpose |
|------|---------|
| **main.dart** | Starts the app, sets theme (black/white), shows HomeScreen first |
| **placeholders.dart** | Marvel characters, pun usernames (romanoffthebw, thor_raggin_on), captions, poster image URLs. Change these to update content. |
| **mock_api.dart** | Simulates loading. Returns placeholder data after a short delay. Replace with real HTTP calls next week. |
| **post.dart** | Defines a Post (id, author, caption, imageUrl, videoUrl, likes, comments). Used by feed. |
| **home_screen.dart** | Bottom nav: Home, Search, Add, Reels, Profile. Profile tab shows ProfilesListScreen. |
| **profiles_list_screen.dart** | Lists 5 Marvel accounts; tap one to open ProfileDetailScreen. |
| **profile_detail_screen.dart** | One profile: avatar, full name, bio, posts/followers/following, 6-image grid. |
| **feed_screen.dart** | App bar, loads posts from MockApi, shows StoriesStrip + list of InstagramPostCards. Handles loading/error states. |
| **stories_strip.dart** | Horizontal ListView of circles. Each circle = character poster + username. Height 115 prevents overflow. |
| **instagram_post_card.dart** | One post: CircleAvatar, username, image or video, heart/comment/share icons, caption. Icons have empty `onPressed: () {}` for now. |
| **video_post_widget.dart** | VideoPlayerController loads URL, shows play/pause button. Uses video_player package. |

---

## Marvel Content (placeholders.dart)

- **romanoffthebw** = Natasha Romanoff / Black Widow
- **tony_stark_contrast** = Tony Stark / Iron Man
- **thor_raggin_on** = Thor + Ragnarok pun (video post – replace URL with Thor bridge battle .mp4 when you have it)
- **cap_americas_ass** = Captain America ("America's ass" quote)
- **loki_lowkey** = Loki + "lowkey"

**Images:** We use picsum.photos so images load reliably in Flutter web (Wikipedia often blocks cross-origin requests). For real Marvel posters, you’d need URLs that allow CORS or run the app on Android/iOS where it can work.

**Video:** The Thor Ragnarok bridge clip is copyrighted; there’s no free public .mp4. The app uses Big Buck Bunny as a placeholder. To use a real clip: host your own .mp4 (e.g. upload to a server or use a file URL) and put that URL in `placeholders.dart` → feedPosts → thor_raggin_on → videoUrl.

---

## Overflow Fix (stories_strip.dart)

The "overflowed bottom" error was fixed by:
1. Increasing height from 100 → 115
2. Reducing vertical padding
3. Adding `maxLines: 1` and `overflow: TextOverflow.ellipsis` to the username text
4. Using `ClipOval` so images fit inside the circle
