import 'package:flutter/material.dart';

import 'package:class_connect/features/auth/presentation/pages/splash_page.dart';
import 'package:class_connect/features/auth/presentation/pages/welcome_page.dart';
import 'package:class_connect/features/auth/presentation/pages/onboarding_page_2.dart';
import 'package:class_connect/features/auth/presentation/pages/login_page.dart';
import 'package:class_connect/features/auth/presentation/pages/register_page.dart';

import 'package:class_connect/features/feed/domain/feed_item.dart';
import 'package:class_connect/features/feed/presentation/pages/feed_page.dart';
import 'package:class_connect/features/feed/presentation/pages/create_item_page.dart';
import 'package:class_connect/features/feed/presentation/pages/create_post_form_page.dart';

import 'package:class_connect/features/search/presentation/pages/search_page.dart';
import 'package:class_connect/features/notifications/presentation/pages/notifications_page.dart';

import 'package:class_connect/features/messages/presentation/pages/messages_inbox_page.dart';
import 'package:class_connect/features/messages/presentation/pages/contacts_page.dart';
import 'package:class_connect/features/messages/presentation/pages/chat_thread_page.dart';

import 'package:class_connect/features/profile/presentation/pages/profile_page.dart';
import 'package:class_connect/features/profile/presentation/pages/settings_page.dart';
import 'package:class_connect/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:class_connect/features/profile/presentation/pages/privacy_security_page.dart';
import 'package:class_connect/features/profile/presentation/pages/notifications_settings_page.dart';
import 'package:class_connect/features/profile/presentation/pages/appearance_page.dart';
import 'package:class_connect/features/profile/presentation/pages/help_page.dart';
import 'package:class_connect/features/profile/presentation/pages/about_page.dart';
import 'package:class_connect/features/profile/presentation/pages/language_page.dart';

import 'package:class_connect/features/resources/presentation/pages/resources_page.dart';

abstract final class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String onboarding2 = '/onboarding-2';
  static const String login = '/login';
  static const String register = '/register';

  static const String home = '/home';
  static const String search = '/search';
  static const String notifications = '/notifications';
  static const String profile = '/profile';

  static const String createItem = '/create-item';
  static const String createPostForm = '/create-post-form';

  static const String messages = '/messages';
  static const String contacts = '/contacts';
  static const String chatThread = '/chat-thread';

  static const String settings = '/settings';
  static const String editProfile = '/edit-profile';
  static const String privacySecurity = '/privacy-security';
  static const String notificationsSettings = '/notifications-settings';
  static const String appearance = '/appearance';
  static const String help = '/help';
  static const String about = '/about';
  static const String resources = '/resources';
  static const String language = '/language';

  static Map<String, WidgetBuilder> get routes => {
        splash: (_) => const SplashPage(),
        welcome: (_) => const WelcomePage(),
        onboarding2: (_) => const OnboardingPage2(),
        login: (_) => const LoginPage(),
        register: (_) => const RegisterPage(),

        home: (_) => const FeedPage(),
        search: (_) => const SearchPage(),
        notifications: (_) => const NotificationsPage(),
        profile: (_) => const ProfilePage(),

        createPostForm: (_) => const CreatePostFormPage(),

        messages: (_) => const MessagesInboxPage(),
        contacts: (_) => const ContactsPage(),

        settings: (_) => const SettingsPage(),
        editProfile: (_) => const EditProfilePage(),
        privacySecurity: (_) => const PrivacySecurityPage(),
        notificationsSettings: (_) => const NotificationsSettingsPage(),
        appearance: (_) => const AppearancePage(),
        help: (_) => const HelpPage(),
        about: (_) => const AboutPage(),
        resources: (_) => const ResourcesPage(),
        language: (_) => const LanguagePage(),
      };

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case createItem:
        final kind = _parseKind(settings.arguments);
        return _page(settings, CreateItemPage(kind: kind));

      case chatThread:
        final id = settings.arguments;
        if (id is String && id.isNotEmpty) {
          return _page(settings, ChatThreadPage(conversationId: id));
        }
        return _error(settings, 'chatThread attend un String conversationId');

      default:
        return _error(settings, 'Route inconnue: ${settings.name}');
    }
  }

  static FeedKind _parseKind(Object? args) {
    if (args is FeedKind) return args;
    if (args is String) {
      switch (args) {
        case 'chat':
          return FeedKind.chat;
        case 'annonce':
          return FeedKind.annonce;
        case 'question':
          return FeedKind.question;
        case 'post':
          return FeedKind.post;
      }
    }
    return FeedKind.chat;
  }

  static MaterialPageRoute _page(RouteSettings s, Widget child) {
    return MaterialPageRoute(builder: (_) => child, settings: s);
  }

  static MaterialPageRoute _error(RouteSettings s, String message) {
    return MaterialPageRoute(
      settings: s,
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Navigation error')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(message),
        ),
      ),
    );
  }
}