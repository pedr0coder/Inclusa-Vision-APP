import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: 'SUA_CHAVE_GEMINI_AQUI');

  static Future<String> extractDestination(String voiceCommand) async {
    final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _apiKey);
    
    final prompt = '''
    Você é a inteligência artificial do app Inclusa Vision.
    O usuário com deficiência visual falou o seguinte comando: "$voiceCommand"
    
    Sua tarefa: Extraia APENAS o nome do local de destino. 
    Não responda com frases completas, não coloque ponto final, apenas o nome do local.
    
    Exemplos:
    - "me leva pro terminal central por favor" -> Terminal Central
    - "quero ir para o hospital regional" -> Hospital Regional
    - "qual ônibus pego pra ir na prefeitura?" -> Prefeitura
    ''';

    try {
      final response = await model.generateContent([Content.text(prompt)]);
      return response.text?.trim() ?? '';
    } catch (e) {
      return 'Erro na conexão com o assistente';
    }
  }
}