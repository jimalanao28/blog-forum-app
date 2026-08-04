import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'providers/auth_providers.dart';
import 'providers/post_provider.dart';
import 'providers/comment_providers.dart';
import 'screens/posts/post_list_screen.dart';
import 'screens/posts/post_detail_screen.dart';
import 'screens/posts/post_form_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/profile/profile_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://eyiinyqanefqwrjxfpik.supabase.co',
    publishableKey: 'sb_publishable_ic0wxvy6apaBUeOWf2-gkg_ounyBRg1',
  );
  runApp(const MyApp());
}

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const PostListScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/posts/create',
      builder: (context, state) => const PostFormScreen(),
    ),
    GoRoute(
      path: '/posts/:id',
      builder: (context, state) =>
          PostDetailScreen(postId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/posts/:id/edit',
      builder: (context, state) =>
          PostFormScreen(postId: state.pathParameters['id']),
    ),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => PostProvider()),
        ChangeNotifierProvider(create: (_) => CommentProvider()),
      ],
      child: MaterialApp.router(title: 'Blog Forum', routerConfig: _router),
    );
  }
}
