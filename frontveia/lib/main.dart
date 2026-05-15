import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

void main() async {
  const String baseUrl = "http://10.68.21.78:5000";

// Mostrar salas
  final response = await http.get(Uri.parse(baseUrl));
  List salas = jsonDecode(response.body);
  if (response.statusCode == 200){
    for (int i = 0; i<salas.length; i++){
      print("Nome da sala: ${salas[i]["sala"]}, Status:, ${salas[i]["status"]}, Vagas: ${salas[i]["vagas"]}");
    }
  } else {
    print("Response ta um lixo pai! Deu 200 não vei");
  }

//login
  print("Login:");
  stdout.write("Digite o seu nome: ");
  String? nome = stdin.readLineSync();
  stdout.write("Digite o nome da sala: ");
  String? sala = stdin.readLineSync();

//entrar na sala
  final entrar = await http.post(
    Uri.parse("$baseUrl/join/$sala"),
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({"name": "$nome"}),
  );

//verificação
  if (entrar.statusCode != 200) {
    print("Erro ao entrar na sala: ${entrar.body}");
    return;
  }

//token
  var dados = jsonDecode(entrar.body);
  String token = dados['token'];
  print("Conectado! Aguardando oponente...\n");

//gameplay
  while (true) {
    try {
      // ... dentro do while(true) ...
//desenhar tabuleiro

      void desenharTabuleiro(List board) {
        print("\n      BOM JOGO!!!");
        print(
            "  ${board[0] == '' ? '0' : board[0]} | ${board[1] == '' ? '1' : board[1]} | ${board[2] == '' ? '2' : board[2]} ");
        print(" ---+---+---");
        print(
            "  ${board[3] == '' ? '3' : board[3]} | ${board[4] == '' ? '4' : board[4]} | ${board[5] == '' ? '5' : board[5]} ");
        print(" ---+---+---");
        print(
            "  ${board[6] == '' ? '6' : board[6]} | ${board[7] == '' ? '7' : board[7]} | ${board[8] == '' ? '8' : board[8]} \n");
      }

      final estado = await http.get(Uri.parse("$baseUrl/state/$sala"));
      var res = jsonDecode(estado.body);

      List board = res['board'];
      String turnSimbolo = res['turn']; // Retorna "X" ou "O"
      Map jogadores = res['jogadores']; // Ex: {"X": "Rapovara"}

// Descobrimos quem é o dono do símbolo da vez
      String? nomeDaVez = jogadores[turnSimbolo];

      print("\x1B[2J\x1B[0;0H"); // Limpa tela

      desenharTabuleiro(board);

      if (res['winner'] != null) {
        print("FIM DE JOGO! Vencedor: ${res['winner']}");
        break;
      }

      // VERIFICA EMPATE
      if (!board.contains('')) {
        print("FIM DE JOGO! EMPATE!");
        break;
      }

// Comparação correta: o nome que você digitou no login é igual ao nome do dono do símbolo "X"?
      if (nomeDaVez == nome) {
        stdout.write("SUA VEZ ($turnSimbolo)! Escolha (0-8): ");
        String? input = stdin.readLineSync();
        int? pos = int.tryParse(input ?? "");

        if (pos != null) {
          await http.post(
            Uri.parse("$baseUrl/move/$sala"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({"token": token, "index": pos}),
          );
        }
      } else {
        print("Aguardando oponente ($turnSimbolo)...");
        await Future.delayed(Duration(seconds: 2));
      }
    } catch (e) {
      print("Erro no jogo: $e");
    }
  }
}
  // Endpoint / - GET
  //final response = await http.get(Uri.parse(baseUrl));

  // Endpoint /state/<sala> - GET
  //final response = await http.get(Uri.parse("$baseUrl/state/$sala"));

  // Endpoint /join/<sala> - POST
  // final response = await http.post(Uri.parse("$baseUrl/join/$sala"),
  //  headers: {"Content-Type": "application/json"},
  //  body: jsonEncode({"name": "Luiz"}),
  // );

  // Endpoint /move/<sala> - POST
  //final response = await http.post(
  //        Uri.parse("$baseUrl/move/$sala"),
  //        headers: {"Content-Type": "application/json"},
  //        body: jsonEncode({"token": token, "index": pos}),
  //      );

  // Endpoint /reset/<sala> - POST
  //final response = await http.post(
  //        Uri.parse("$baseUrl/reset/$sala"),
  //        headers: {"Content-Type": "application/json"},
  //        body: jsonEncode({"token": token}),
  //      );

  //print(jsonDecode(response.body));
  //print(response.statusCode);
