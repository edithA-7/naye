import 'dart:convert';
import 'package:http/http.dart' as http;

class EmailService {
  // ⚠️ Reemplaza esto con tu API KEY de SendGrid
  static const String _apiKey = "624MUJVG9EAPALK89XA7WCAA";

  // ⚠️ Reemplaza esto con tu correo remitente verificado
  static const String _fromEmail = "andiedith543@gmail.com";
  static const String _fromName = "STARSHOT";

  // ================================================
  //  Enviar correo de bienvenida
  // ================================================
  static Future<bool> sendWelcomeEmail({
    required String toEmail,
    required String toName,
  }) async {
    final url = Uri.parse("https://api.sendgrid.com/v3/mail/send");

    final body = {
      "personalizations": [
        {
          "to": [
            {"email": toEmail, "name": toName}
          ],
          "subject": "Bienvenida a STARSHOT ✨"
        }
      ],
      "from": {"email": _fromEmail, "name": _fromName},
      "content": [
        {
          "type": "text/html",
          "value": """
            <h2>✨ ¡Bienvenida a STARSHOT, $toName! ✨</h2>
            <p>Tu registro se completó correctamente.</p>
            <p>Ya puedes participar en desafíos fotográficos, ganar insignias y mucho más.</p>
            <br>
            <p>Gracias por unirte a nuestra comunidad ⭐📸</p>
          """
        }
      ]
    };

    final response = await http.post(
      url,
      headers: {
        "Authorization": "Bearer $_apiKey",
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    return response.statusCode == 202;
  }

  // ================================================
  //  Enviar correo de GANADOR DEL DESAFÍO
  // ================================================
  static Future<bool> sendWinnerEmail({
    required String toEmail,
    required String toName,
    required String challengeName,
  }) async {
    final url = Uri.parse("https://api.sendgrid.com/v3/mail/send");

    final body = {
      "personalizations": [
        {
          "to": [
            {"email": toEmail, "name": toName}
          ],
          "subject": "🏆 ¡Ganaste el desafío semanal de STARSHOT!"
        }
      ],
      "from": {"email": _fromEmail, "name": _fromName},
      "content": [
        {
          "type": "text/html",
          "value": """
            <h2>🏆 ¡Felicidades, $toName!</h2>
            <p>Has ganado el desafío semanal:</p>
            <h3><strong>$challengeName</strong></h3>
            <p>Tu foto recibió la mayor cantidad de votos ⭐.</p>
            <p>Has ganado una insignia especial dentro de la app.</p>
            <br>
            <p>¡Sigue participando y brillando! 📸✨</p>
          """
        }
      ]
    };

    final response = await http.post(
      url,
      headers: {
        "Authorization": "Bearer $_apiKey",
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    return response.statusCode == 202;
  }
}
