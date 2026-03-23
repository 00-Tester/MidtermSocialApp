# How MARVELSTAGRAM Works – A Beginner’s Guide

This guide explains how the app works in simple terms. It’s written for beginners.

---

## Part 1: The Big Picture

### What is Flutter?

Flutter is a tool that turns your code into an app (like an app you see on your phone). You write instructions in a language called Dart, and Flutter draws the screens and buttons for you.

### What is a Widget?

Think of a **widget** like a LEGO block. Everything in the app is built from widgets:
- A **Text** widget = words on screen
- An **Image** widget = a picture
- A **Button** widget = something you can tap
- A **Column** widget = things stacked on top of each other
- A **Row** widget = things next to each other

You combine widgets to build screens. For example: “Put a Text widget and a Button widget inside a Column” = words with a button below them.

### How Does the App Start?

When you run the app, this is what happens, step by step:

1. **main() runs** – This is like the “start” button. It’s in `main.dart`.
2. **main() calls runApp()** – This tells Flutter: “Start showing my app!”
3. **SocialFeedApp is built** – This is the root of the app. It sets up colors and styles.
4. **HomeScreen is shown** – The first screen you see. It has the bottom navigation bar and the main content.

It’s like turning on a TV: you press the power button (main), the TV boots (runApp), and then you see the first channel (HomeScreen).

---

## Part 2: File by File

### 📄 main.dart – Where Everything Begins

**What it does:** This file is the entry point. It starts the app and sets the theme (colors, fonts, etc.).

**Important parts:**

```dart
void main() {
  runApp(const SocialFeedApp());
}
```
- `main()` – The function that runs first when the app starts.
- `runApp()` – Tells Flutter to display the app.
- `SocialFeedApp` – The root widget that wraps the whole app.

```dart
return MaterialApp(
  title: Placeholders.appName,  // "MARVELSTAGRAM"
  theme: ThemeData(...),        // Colors: black, white
  home: const HomeScreen(),     // First screen shown
);
```
- `MaterialApp` – The top-level container. It holds everything.
- `home` – The screen that appears when the app opens. Here it’s `HomeScreen`.

**Why it matters:** If you change `Placeholders.appName`, the app title changes. If you change `home:`, you change the first screen.

---

### 📄 home_screen.dart – The Main Hub

**What it does:** Shows the bottom navigation bar (Home, Search, Add, Reels, Profile) and the current screen.

**Important parts:**

```dart
int _currentIndex = 0;
```
- This number remembers which tab is selected.
- 0 = Home, 1 = Search, 2 = Add, 3 = Reels, 4 = Profile.
- When you tap a tab, this number changes.

```dart
final List<Widget> _screens = const [
  FeedScreen(),           // Tab 0
  PlaceholderScreen(...), // Tab 1
  PlaceholderScreen(...), // Tab 2
  PlaceholderScreen(...), // Tab 3
  ProfilesListScreen(),   // Tab 4
];
```
- A list of the five screens, one per tab.
- Flutter doesn’t create them every time; they’re built once and kept in memory.

```dart
body: IndexedStack(
  index: _currentIndex,
  children: _screens,
),
```
- `IndexedStack` – Shows only one child at a time.
- `index: _currentIndex` – Chooses which one to show (0, 1, 2, 3, or 4).

```dart
onTap: (i) => setState(() => _currentIndex = i),
```
- When you tap a tab, `i` is that tab’s index (0–4).
- `setState()` – Tells Flutter: “My state changed, please redraw.”
- `_currentIndex = i` – Updates which tab is selected.

**Flow:** Tap tab 2 → `_currentIndex` becomes 2 → `setState()` runs → Flutter rebuilds → `IndexedStack` shows the third screen.

---

### 📄 placeholders.dart – The Fake Data Box

**What it does:** Stores all the fake data (usernames, captions, image URLs, bios, etc.) that the app shows.

**Important parts:**

```dart
static const String appName = 'MARVELSTAGRAM';
```
- The app name used in the top bar.
- `static` = belongs to the class, not to individual objects.
- `const` = does not change.

```dart
static const List<FeedPostPlaceholder> feedPosts = [
  FeedPostPlaceholder(
    username: 'romanoffthebw',
    caption: 'Red in my ledger?...',
    imageUrl: 'https://picsum.photos/seed/bw/800/800',
    ...
  ),
  ...
];
```
- A list of “posts.” Each post has a username, caption, image or video, likes, comments.
- This is the data you see in the feed.

```dart
static const List<StoryPlaceholder> stories = [
  StoryPlaceholder(username: 'romanoffthebw', imageUrl: '...'),
  ...
];
```
- A list of stories (the circles at the top).
- Each story has a username and an image URL.

```dart
static const List<ProfilePlaceholder> profiles = [...];
```
- A list of profiles. Each has username, full name, bio, avatar, stats, and grid images.

**Why it matters:** To change the content (usernames, captions, images), you edit this file.

---

### 📄 mock_api.dart – The Fake Server

**What it does:** Pretends to be a real server that sends data over the internet. Right now it only reads from `placeholders.dart`.

**Important parts:**

```dart
static Future<List<Post>> getFeed() async {
  await Future.delayed(const Duration(milliseconds: 600));
  return Placeholders.feedPosts.map((p) => Post.fromPlaceholder(p)).toList();
}
```
- `Future` = “This will give a result later.”
- `async` = “This function can wait for things to finish.”
- `await Future.delayed(...)` = “Wait 600 milliseconds.” (Simulates slow internet.)
- `Placeholders.feedPosts` = The list of fake posts.
- `map((p) => Post.fromPlaceholder(p))` = Turns each placeholder into a `Post` object.
- `.toList()` = Converts the result to a list.

**Why it matters:** Later you can replace this with real HTTP calls (like `http.get(...)`) and load data from a real server.

---

### 📄 feed_screen.dart – The Main Feed

**What it does:** Shows the feed: app bar, stories strip, and list of posts. It loads data from `MockApi`.

**Important parts:**

```dart
List<Post> _posts = [];   // The list of posts (starts empty)
bool _loading = true;     // Are we still loading?
String? _error;           // Error message if something goes wrong
```
- `_posts` – Will hold the loaded posts.
- `_loading` – True while waiting for data, false when done.
- `_error` – Set if loading fails.

```dart
@override
void initState() {
  super.initState();
  _loadFeed();
}
```
- `initState()` – Runs once when this screen is first shown.
- `_loadFeed()` – Starts loading posts.

```dart
Future<void> _loadFeed() async {
  setState(() { _loading = true; _error = null; });
  try {
    final posts = await MockApi.getFeed();
    setState(() {
      _posts = posts;
      _loading = false;
    });
  } catch (e) {
    setState(() {
      _error = e.toString();
      _loading = false;
    });
  }
}
```
- First `setState`: show loading, clear any old error.
- `await MockApi.getFeed()`: get posts (waits for them).
- Second `setState`: save posts, stop loading.
- `catch`: if anything fails, save the error and stop loading.

```dart
Widget _buildBody() {
  if (_loading) return ... CircularProgressIndicator();
  if (_error != null) return ... error message + Retry button;
  return ... the feed (stories + posts);
}
```
- While loading: show a spinner.
- If there’s an error: show the error and a Retry button.
- Otherwise: show the feed.

```dart
CustomScrollView(
  slivers: [
    SliverToBoxAdapter(child: StoriesStrip(...)),  // Stories at top
    SliverList(                                  // List of posts
      delegate: SliverChildBuilderDelegate(
        (context, index) => InstagramPostCard(post: _posts[index]),
        childCount: _posts.length,
      ),
    ),
    SliverToBoxAdapter(child: SizedBox(height: 24)),  // Space at bottom
  ],
)
```
- `CustomScrollView` – A scrollable area.
- `SliverToBoxAdapter` – Wraps normal widgets so they work in a scroll view.
- `SliverList` – A list that’s built lazily (one post at a time as you scroll).
- `SliverChildBuilderDelegate` – Builds each post from `_posts[index]`.

---

### 📄 instagram_post_card.dart – One Post

**What it does:** Draws a single post: avatar, username, image (or video), action icons, and caption.

**Important parts:**

```dart
class InstagramPostCard extends StatelessWidget {
  final Post post;
```
- This widget receives a `Post` and shows it.
- `StatelessWidget` = It doesn’t change over time based on user input.

```dart
return Column(
  children: [
    _buildHeader(),                      // Avatar + username + menu
    if (post.imageUrl != null) _buildImage(),   // Image if present
    if (post.videoUrl != null) VideoPostWidget(...),  // Video if present
    _buildActions(),                     // Heart, comment, share, bookmark
    if (post.content.isNotEmpty) _buildCaption(),   // Caption if present
  ],
);
```
- A `Column` stacks things vertically.
- `if (condition) widget` – Only adds that widget when the condition is true.

```dart
CircleAvatar(
  radius: 18,
  child: Text(post.authorName[0].toUpperCase()),
)
```
- A round avatar.
- If there’s no image, it shows the first letter of the username.

```dart
Image.network(
  post.imageUrl!,
  loadingBuilder: (context, child, loadingProgress) {...},
  errorBuilder: (context, error, stackTrace) {...},
)
```
- Loads an image from a URL.
- `loadingBuilder`: what to show while loading (e.g. spinner).
- `errorBuilder`: what to show if loading fails (e.g. broken image icon).

```dart
IconButton(icon: const Icon(Icons.favorite_border), onPressed: () {});
```
- `onPressed: () {}` – Empty function: nothing happens when pressed. (For later.)

---

### 📄 stories_strip.dart – The Story Circles

**What it does:** Shows a horizontal row of story circles (avatar + username). You can scroll left/right.

**Important parts:**

```dart
return SizedBox(
  height: 115,
  child: ListView.builder(
    scrollDirection: Axis.horizontal,
```
- `SizedBox(height: 115)` – Gives a fixed height so nothing overflows.
- `ListView.builder` – Builds a scrollable list.
- `scrollDirection: Axis.horizontal` – Scroll left and right instead of up and down.

```dart
itemCount: stories.length,
itemBuilder: (context, index) {
  final s = stories[index];
  return Padding(
    child: Column(
      children: [
        Container(/* circle with image or letter */),
        Text(s.username),
      ],
    ),
  );
},
```
- For each index from 0 to `stories.length - 1`, we build one story.
- Each story is a `Column`: circle on top, username below.
- `errorBuilder` on the image shows a letter if the image fails to load.

---

### 📄 video_post_widget.dart – The Video Player

**What it does:** Shows a video and a play/pause button.

**Important parts:**

```dart
class VideoPostWidget extends StatefulWidget {
  final String videoUrl;
```
- `StatefulWidget` = This widget can change over time (play/pause, loaded/loading).

```dart
_controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
  ..initialize().then((_) {
    setState(() {});  // Redraw when video is ready
  });
```
- `VideoPlayerController` – Controls the video (play, pause, etc.).
- `initialize()` – Loads the video. When done, `setState` redraws the widget.

```dart
@override
void dispose() {
  _controller.dispose();
  super.dispose();
}
```
- When the widget is removed, we must release the video controller. Otherwise it keeps using memory.

```dart
if (_controller.value.isPlaying)
  Icons.pause_circle
else
  Icons.play_circle
```
- Shows pause icon when playing, play icon when paused.
- Tapping the button toggles play/pause and calls `setState` so the icon updates.

---

### 📄 profile_detail_screen.dart & profiles_list_screen.dart

**ProfilesListScreen:**  
- Shows a list of the 5 Marvel accounts.
- Each row has avatar, username, full name, and a chevron.
- Tapping a row opens that account’s profile.

**ProfileDetailScreen:**  
- Shows one profile: avatar, full name, bio, stats (posts/followers/following), and a grid of 6 images.
- Reached when you tap an account in the list.

---

## Part 3: How Data Flows

```
placeholders.dart (fake data)
        ↓
mock_api.dart (reads that data, adds a short delay)
        ↓
feed_screen.dart (calls MockApi, stores posts in _posts)
        ↓
InstagramPostCard (receives one Post, displays it)
```

1. `placeholders.dart` has the lists of posts, stories, and profiles.
2. `mock_api.dart` gets that data and returns it (with a fake delay).
3. `feed_screen.dart` calls `MockApi.getFeed()`, saves the result in `_posts`, and rebuilds.
4. For each post in `_posts`, it creates an `InstagramPostCard(post: _posts[index])`.
5. Each `InstagramPostCard` receives one `Post` and draws it on screen.

---

## Part 4: Key Words Explained

| Word | Meaning |
|------|---------|
| **Widget** | A building block for the UI (text, image, button, layout, etc.) |
| **StatelessWidget** | A widget that doesn’t change over time |
| **StatefulWidget** | A widget that can change (e.g. play/pause, loading) |
| **setState** | Tells Flutter “my state changed, please redraw” |
| **build** | The method that returns the widget tree (the UI) |
| **async / await** | Used for operations that take time (loading data, etc.) |
| **Future** | A value that will be available later |
| **import** | Brings code from another file into the current file |

---

## Part 5: Quick Reference – What to Edit Where

| Want to change… | Edit… |
|------------------|--------|
| App name | `placeholders.dart` → `appName` |
| Usernames, captions, images | `placeholders.dart` → `feedPosts`, `stories`, `profiles` |
| Profile bios, names, stats | `placeholders.dart` → `profiles` |
| Which screen is first | `main.dart` → `home:` |
| Bottom tab icons or behavior | `home_screen.dart` |
| How a post looks | `instagram_post_card.dart` |
| How stories look | `stories_strip.dart` |
| How the feed is laid out | `feed_screen.dart` |

---

That’s it. You now have a step‑by‑step picture of how the app works.
