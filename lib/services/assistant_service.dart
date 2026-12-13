import 'package:flutter/foundation.dart';
import '../models/chat_message.dart';
import 'api_client.dart';

// Servizio per la guida interattiva e le risposte automatiche sui servizi camerali
class AssistantService extends ChangeNotifier {
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isTyping => _isTyping;

  AssistantService() {
    _initWelcome();
  }

  void _initWelcome() {
    _messages.add(
      ChatMessage(
        id: 'msg_0',
        text: 'Buongiorno! Sono Virgilio, il tuo assistente per le pratiche e il fascicolo d\'impresa. Come posso aiutarti oggi?',
        timestamp: DateTime.now(),
        sender: MessageSender.assistant,
        actionOptions: [
          'Richiedi Visura Aggiornata',
          'Come depositare un Bilancio',
          'Verifica Domicilio Digitale (PEC)',
          'Stato pagamenti diritto annuale',
        ],
      ),
    );
  }

  Future<void> sendUserMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMsg = ChatMessage(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      text: text,
      timestamp: DateTime.now(),
      sender: MessageSender.user,
    );
    _messages.add(userMsg);
    notifyListeners();

    _isTyping = true;
    notifyListeners();

    String replyText;
    try {
      final data = await Api.request('POST', '/assistant', body: {'message': text});
      replyText = (data is Map && data['reply'] is String)
          ? data['reply'] as String
          : 'Risposta non valida dal server.';
    } on ApiException catch (e) {
      replyText = e.message;
    }
    _messages.add(
      ChatMessage(
        id: 'ast_${DateTime.now().millisecondsSinceEpoch}',
        text: replyText,
        timestamp: DateTime.now(),
        sender: MessageSender.assistant,
      ),
    );

    _isTyping = false;
    notifyListeners();
  }

  String _generateSmartResponse(String prompt) {
    final lower = prompt.toLowerCase();
    if (lower.contains('visura')) {
      return 'Puoi scaricare la tua Visura Camerale Ordinaria o Storica direttamente nella sezione "Documenti". Il file include il codice QR per la verifica anti-contraffazione.';
    } else if (lower.contains('bilancio')) {
      return 'I bilanci societari sono disponibili in formato PDF/A ed XBRL. Il deposito va effettuato entro 30 giorni dall\'assemblea di approvazione.';
    } else if (lower.contains('pec') || lower.contains('domicilio')) {
      return 'Il Domicilio Digitale registrato per la tua impresa risulta regolarmente attivo e censito su INI-PEC.';
    } else if (lower.contains('diritto') || lower.contains('pagamento')) {
      return 'Il tributo per il diritto annuale camerale scade di norma con il primo acconto delle imposte sui redditi. Puoi verificare gli F24 tramite il portale dedicato.';
    } else {
      return 'Ho preso nota della tua richiesta su "$prompt". Puoi consultare il menu dei documenti o richiedere il contatto diretto con uno sportello camerale territoriale.';
    }
  }

  void clearHistory() {
    _messages.clear();
    _initWelcome();
    notifyListeners();
  }
}
