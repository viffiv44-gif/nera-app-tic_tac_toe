import 'package:flutter/material.dart';

void main() => runApp(const TicTacToeApp());

class TicTacToeApp extends StatelessWidget {
  const TicTacToeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Хрестики-нолики',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const int size = 3;
  late List<String> board;
  late bool isXTurn;
  String? winner;

  int xWins = 0;
  int oWins = 0;
  int draws = 0;

  @override
  void initState() {
    super.initState();
    _resetBoard();
  }

  void _resetBoard() {
    setState(() {
      board = List.filled(size * size, '');
      isXTurn = true;
      winner = null;
    });
  }

  void _onTap(int index) {
    if (board[index].isNotEmpty || winner != null) return;
    setState(() {
      board[index] = isXTurn ? 'X' : 'O';
      isXTurn = !isXTurn;
      winner = _checkWinner();
      if (winner != null) {
        if (winner == 'X') xWins++;
        if (winner == 'O') oWins++;
      } else if (!board.contains('')) {
        winner = 'draw';
        draws++;
      }
    });
  }

  String? _checkWinner() {
    const lines = [
      [0, 1, 2],
      [3, 4, 5],
      [6, 7, 8],
      [0, 3, 6],
      [1, 4, 7],
      [2, 5, 8],
      [0, 4, 8],
      [2, 4, 6],
    ];
    for (final line in lines) {
      final a = board[line[0]];
      if (a.isNotEmpty && a == board[line[1]] && a == board[line[2]]) {
        return a;
      }
    }
    return null;
  }

  Color _cellColor(int index) {
    if (board[index] == 'X') return Colors.deepPurple.shade100;
    if (board[index] == 'O') return Colors.teal.shade100;
    return Colors.white;
  }

  String get _statusText {
    if (winner == 'X') return 'Переміг X! 🎉';
    if (winner == 'O') return 'Перемогло O! 🎉';
    if (winner == 'draw') return 'Нічия! 🤝';
    return 'Хід: ${isXTurn ? 'X' : 'O'}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Хрестики-нолики'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _statusText,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: winner == null
                      ? (isXTurn ? Colors.deepPurple : Colors.teal)
                      : Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.deepPurple.shade50,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _buildScoreRow(),
                    const SizedBox(height: 16),
                    _buildBoard(),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _resetBoard,
                icon: const Icon(Icons.refresh),
                label: const Text('Грати знову'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  textStyle: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScoreRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _scoreChip('X', xWins, Colors.deepPurple),
        _scoreChip('Нічиї', draws, Colors.grey),
        _scoreChip('O', oWins, Colors.teal),
      ],
    );
  }

  Widget _scoreChip(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: color),
        ),
        Text(
          '$value',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildBoard() {
    return Column(
      children: List.generate(size, (row) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(size, (col) {
            final index = row * size + col;
            return _buildCell(index);
          }),
        );
      }),
    );
  }

  Widget _buildCell(int index) {
    final isWinningHighlight = winner != null &&
        winner != 'draw' &&
        _isInWinningLine(index);

    return Padding(
      padding: const EdgeInsets.all(4),
      child: GestureDetector(
        onTap: () => _onTap(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: isWinningHighlight ? Colors.amber.shade200 : _cellColor(index),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.deepPurple.shade200,
              width: 2,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Text(
              board[index],
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: board[index] == 'X'
                    ? Colors.deepPurple
                    : Colors.teal,
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool _isInWinningLine(int index) {
    const lines = [
      [0, 1, 2],
      [3, 4, 5],
      [6, 7, 8],
      [0, 3, 6],
      [1, 4, 7],
      [2, 5, 8],
      [0, 4, 8],
      [2, 4, 6],
    ];
    for (final line in lines) {
      final a = board[line[0]];
      if (a.isNotEmpty &&
          a == board[line[1]] &&
          a == board[line[2]] &&
          line.contains(index)) {
        return true;
      }
    }
    return false;
  }
}
