// MOCK API - Pretends to load data from a server (but actually uses our placeholder data)
// Later you can replace this with real internet calls
// =============================================================================

import '../config/placeholders.dart';
import '../models/post.dart';

class MockApi {
  // Get the list of posts (waits a tiny bit to feel like real loading)
  static Future<List<Post>> getFeed() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return Placeholders.feedPosts.map((p) => Post.fromPlaceholder(p)).toList();
  }

  // Get the list of stories for the top row
  static List<StoryPlaceholder> getStories() {
    return Placeholders.stories;
  }
}
