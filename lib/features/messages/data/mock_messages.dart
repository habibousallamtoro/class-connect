import 'dart:math';
import '../domain/message_models.dart';

const String aiContactId = 'cc_ai_assistant';

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty) return '?';
  final a = parts.first.isNotEmpty ? parts.first[0] : '?';
  final b = parts.length > 1 && parts.last.isNotEmpty ? parts.last[0] : '';
  return (a + b).toUpperCase();
}

Contact buildAiContact() {
  return const Contact(
    id: aiContactId,
    name: 'ClassConnect AI',
    initials: 'AI',
  );
}

List<Contact> buildMockContacts() {
  final names = <String>[
    'Awa Diop',
    'Moussa Ba',
    'Fatou Ndiaye',
    'Délégué PSM',
    'Rhéné',
    'Admin ClassConnect',
    'Ndeye Sarr',
    'Ousmane Fall',
    'Cheikh Ndiaye',
    'Mame Diarra',
    'Ibrahima Sow',
    'Marième Fall',
    'Abdou Aziz',
    'Fanta Diallo',
    'Khadija Sy',
    'Serigne Gueye',
    'Aïssatou Kane',
    'Oumar Sall',
    'Babacar Diagne',
    'Aminata Ba',
    'Prof. Bertin',
    'Younes L.',
    'Groupe Projet',
    'Secrétariat',
    'BDE STGI',
  ];

  final base = List.generate(names.length, (i) {
    final name = names[i];
    return Contact(
      id: 'c_${i + 1}',
      name: name,
      initials: _initials(name),
    );
  });

  // ✅ IA en premier dans la liste des contacts
  return [buildAiContact(), ...base];
}

Conversation buildAiConversation() {
  final now = DateTime.now();

  return Conversation(
    id: aiContactId,
    contact: buildAiContact(),
    unreadCount: 0,
    messages: [
      ChatMessage(
        id: 'ai_welcome_1',
        conversationId: aiContactId,
        text:
            'Bonjour, je suis ClassConnect AI. Je peux résumer un cours, expliquer un concept, reformuler une annonce ou générer des questions de révision.',
        createdAt: now.subtract(const Duration(minutes: 3)),
        fromMe: false,
        type: MessageType.text,
      ),
      ChatMessage(
        id: 'ai_welcome_2',
        conversationId: aiContactId,
        text: 'Exemples : "résume ce cours", "explique Flutter", "rédige une annonce", "génère 5 questions de révision".',
        createdAt: now.subtract(const Duration(minutes: 2)),
        fromMe: false,
        type: MessageType.text,
      ),
    ],
  );
}

List<Conversation> buildMockConversations() {
  final rng = Random(7);
  final contacts = buildMockContacts()
      .where((c) => c.id != aiContactId)
      .toList();

  final snippets = <String>[
    'Tu peux m’envoyer le lien du drive ?',
    'Je viens de push la dernière version.',
    'On se capte après le cours.',
    'Rappel : rendu vendredi 23h59.',
    'Tu as vu le bug sur Chrome ?',
    'Je teste sur Android.',
    'Ça marche chez moi.',
    'Tu peux relire le cahier des charges ?',
    'Je fais la maquette ce soir.',
    'On valide la navigation ?',
    'OK pour B204, merci.',
    'On garde le design minimal.',
    'Tu peux vérifier les routes ?',
    'Je te partage le doc.',
    'On fait un point à 14h.',
    'Tu es dispo 10 min ?',
    'J’ai corrigé le layout.',
    'Le commit est parti.',
    'Je n’ai plus l’erreur.',
    'On fusionne la branche.',
  ];

  final longBodies = <String>[
    'Je regarde et je te dis si je vois un souci sur le responsive.',
    'Sur mobile, le padding du header est trop grand, je pense.',
    'Pour le chat, on fait comme WhatsApp : bulles, timestamps, input bar.',
    'Je préfère qu’on garde le store local simple, sans backend pour le TP.',
    'Si tu veux, on met une liste fictive assez longue pour tester le scroll.',
    'OK, j’ai compris. On fait juste un rendu propre et stable.',
    'Je te confirme que la navigation fonctionne après le dernier patch.',
  ];

  DateTime now = DateTime.now();

  List<ChatMessage> genMessages(String convId, int count) {
    final base = now.subtract(Duration(minutes: rng.nextInt(5000)));
    final msgs = <ChatMessage>[];

    for (int i = 0; i < count; i++) {
      final fromMe = rng.nextBool();
      final text = (rng.nextInt(4) == 0)
          ? longBodies[rng.nextInt(longBodies.length)]
          : snippets[rng.nextInt(snippets.length)];

      msgs.add(
        ChatMessage(
          id: 'm_${convId}_$i',
          conversationId: convId,
          text: text,
          createdAt: base.add(Duration(minutes: i * (2 + rng.nextInt(12)))),
          fromMe: fromMe,
          type: MessageType.text,
        ),
      );
    }

    return msgs;
  }

  final conversations = <Conversation>[
    // ✅ conversation IA au-dessus
    buildAiConversation(),
  ];

  for (int i = 0; i < contacts.length; i++) {
    final c = contacts[i];
    final msgCount = 6 + rng.nextInt(18);
    final unread = rng.nextInt(3);

    conversations.add(
      Conversation(
        id: c.id,
        contact: c,
        messages: genMessages(c.id, msgCount),
        unreadCount: unread,
      ),
    );
  }

  conversations.sort((a, b) {
    final at =
        a.lastMessage?.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    final bt =
        b.lastMessage?.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    return bt.compareTo(at);
  });

  return conversations;
}

// ✅ réponses IA simulées type WhatsApp
String buildAiReply(String prompt) {
  final p = prompt.trim().toLowerCase();

  if (p.contains('résume') || p.contains('resume')) {
    return 'Résumé rapide : le sujet principal porte sur les points essentiels demandés en cours. Concentre-toi sur les définitions, les étapes de fonctionnement et un exemple concret par notion.';
  }

  if (p.contains('explique') || p.contains('c’est quoi') || p.contains('quest ce que')) {
    return 'Explication simple : il faut comprendre le principe général, puis le découper en étapes. Donne-moi le concept exact et je te l’explique de façon claire et structurée.';
  }

  if (p.contains('annonce')) {
    return 'Proposition d’annonce : "Bonjour à tous, merci de noter que [événement / cours / changement] aura lieu [date/heure]. Merci de bien prendre cette information en compte."';
  }

  if (p.contains('question de révision') || p.contains('quiz') || p.contains('questions')) {
    return 'Voici 5 questions de révision possibles :\n1. Quelle est la définition du concept ?\n2. À quoi sert-il ?\n3. Quelles sont les étapes principales ?\n4. Donne un exemple concret.\n5. Quels sont ses avantages et limites ?';
  }

  if (p.contains('flutter')) {
    return 'Flutter est un framework UI de Google qui permet de créer une seule base de code pour mobile, web et desktop. Il utilise Dart et repose sur un système de widgets.';
  }

  if (p.contains('bonjour') || p.contains('salut')) {
    return 'Bonjour. Je suis ClassConnect AI. Je peux t’aider pour les cours, les résumés, les annonces et les révisions.';
  }

  return 'Je peux t’aider à résumer un cours, expliquer une notion, reformuler un message ou générer des questions de révision. Écris une consigne plus précise.';
}