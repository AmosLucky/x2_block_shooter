// Naija Whot - Full Flutter single-file project (main.dart)
// Features:
// - Traditional Whot-like deck
// - Player vs Player over Local Wi‑Fi using UDP (host/join via broadcast)
// - Realistic table look (gradient/texture simulation), card animations
// - Save & load progress via SharedPreferences
// - Clean GameState / CardModel with JSON serialization
// NOTE: This is a prototype for LAN play. For production you should use a secure, reliable transport.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// void main() {
//   runApp(const WhotApp());
// }

class WhotApp extends StatelessWidget {
  const WhotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Naija Whot',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF07121A),
      ),
      home: const HomePage(),
    );
  }
}

// ------------------ Card Model ------------------
enum WhotShape { circle, cross, star, triangle, square, whot }

class CardModel {
  final WhotShape shape;
  final int number; // numbers typically 1-14, WHOT uses 20

  CardModel(this.shape, this.number);

  Map<String, dynamic> toJson() => {'shape': shape.index, 'number': number};
  factory CardModel.fromJson(Map<String, dynamic> j) => CardModel(WhotShape.values[j['shape']], j['number']);

  String display() => shape == WhotShape.whot ? 'WHOT' : number.toString();
  String shapeName() => shape.name.toUpperCase();
}

// ------------------ Game State ------------------
class GameState {
  List<CardModel> playerHand;
  List<CardModel> opponentHand; // for multiplayer: opponent hand count used; cards kept private
  List<CardModel> deck;
  List<CardModel> discard;
  bool playerTurn; // true = local player's turn
  bool isMultiplayer;
  bool isHost; // true if this device is host
  String? winner; // 'player' or 'opponent' or null

  GameState({
    required this.playerHand,
    required this.opponentHand,
    required this.deck,
    required this.discard,
    required this.playerTurn,
    this.isMultiplayer = false,
    this.isHost = false,
    this.winner,
  });

  factory GameState.initial() => GameState(
        playerHand: [],
        opponentHand: [],
        deck: [],
        discard: [],
        playerTurn: true,
      );

  Map<String, dynamic> toJson() => {
        'playerHand': playerHand.map((e) => e.toJson()).toList(),
        'opponentHand': opponentHand.map((e) => e.toJson()).toList(),
        'deck': deck.map((e) => e.toJson()).toList(),
        'discard': discard.map((e) => e.toJson()).toList(),
        'playerTurn': playerTurn,
        'isMultiplayer': isMultiplayer,
        'isHost': isHost,
        'winner': winner,
      };

  factory GameState.fromJson(Map<String, dynamic> j) {
    return GameState(
      playerHand: (j['playerHand'] as List).map((e) => CardModel.fromJson(e)).toList(),
      opponentHand: (j['opponentHand'] as List).map((e) => CardModel.fromJson(e)).toList(),
      deck: (j['deck'] as List).map((e) => CardModel.fromJson(e)).toList(),
      discard: (j['discard'] as List).map((e) => CardModel.fromJson(e)).toList(),
      playerTurn: j['playerTurn'] as bool,
      isMultiplayer: j['isMultiplayer'] as bool? ?? false,
      isHost: j['isHost'] as bool? ?? false,
      winner: j['winner'] as String?,
    );
  }

  String encode() => jsonEncode(toJson());
  static GameState decode(String s) => GameState.fromJson(jsonDecode(s));
}

// ------------------ UDP Multiplayer Controller ------------------
class UdpController {
  RawDatagramSocket? socket;
  final int port;
  InternetAddress? peer;
  StreamSubscription<RawSocketEvent>? _sub;
  Function(String, InternetAddress)? onMessage;

  UdpController({this.port = 4567});

  Future<void> host(Function(String, InternetAddress) onMessage) async {
    socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, port);
    socket!.broadcastEnabled = true;
    this.onMessage = onMessage;
    _sub = socket!.listen(_handleEvent);
  }

  Future<void> discover(Function(String, InternetAddress) onMessage) async {
    socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
    socket!.broadcastEnabled = true;
    this.onMessage = onMessage;
    _sub = socket!.listen(_handleEvent);
    // send discovery
    final msg = utf8.encode(jsonEncode({'cmd': 'discover'}));
    socket!.send(msg, InternetAddress('255.255.255.255'), port);
  }

  void _handleEvent(RawSocketEvent event) {
    if (event == RawSocketEvent.read) {
      final dg = socket!.receive();
      if (dg == null) return;
      final msg = utf8.decode(dg.data);
      final addr = dg.address;
      if (onMessage != null) onMessage!(msg, addr);
    }
  }

  void send(String message) {
    if (socket == null) return;
    final data = utf8.encode(message);
    if (peer != null) {
      socket!.send(data, peer!, port);
    } else {
      socket!.send(data, InternetAddress('255.255.255.255'), port);
    }
  }

  void setPeer(InternetAddress addr) {
    peer = addr;
  }

  Future<void> stop() async {
    await _sub?.cancel();
    socket?.close();
    socket = null;
    peer = null;
  }
}

// ------------------ Home / Menu ------------------
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Naija Whot'), centerTitle: true),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Play Naija Whot — Local Wi‑Fi Multiplayer', textAlign: TextAlign.center, style: TextStyle(fontSize: 18)),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const GameScreen()));
                },
                icon: const Icon(Icons.play_arrow),
                label: const Text('Quick Play (vs AI)'),
                style: ElevatedButton.styleFrom(minimumSize: const Size(220, 48)),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const MultiplayerLobby()));
                },
                icon: const Icon(Icons.wifi),
                label: const Text('Multiplayer (Local Wi‑Fi)'),
                style: ElevatedButton.styleFrom(minimumSize: const Size(220, 48)),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.remove('whot_save');
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved progress cleared')));
                },
                icon: const Icon(Icons.delete),
                label: const Text('Clear Saved Progress'),
                style: ElevatedButton.styleFrom(minimumSize: const Size(220, 48)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------ Multiplayer Lobby ------------------
class MultiplayerLobby extends StatefulWidget {
  const MultiplayerLobby({super.key});

  @override
  State<MultiplayerLobby> createState() => _MultiplayerLobbyState();
}

class _MultiplayerLobbyState extends State<MultiplayerLobby> {
  final UdpController net = UdpController();
  String status = 'Idle';
  InternetAddress? foundHost;
  Timer? _searchTimer;

  @override
  void dispose() {
    _searchTimer?.cancel();
    net.stop();
    super.dispose();
  }

  Future<void> hostGame() async {
    await net.host((msg, addr) => _onNetMessage(msg, addr));
    setState(() {
      status = 'Hosting — waiting for joiners';
    });
    // Start game as host
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => GameScreen(multiplayerController: net, startAsHost: true)));
  }

  Future<void> findGame() async {
    foundHost = null;
    setState(() { status = 'Searching...'; });
    await net.discover((msg, addr) => _onNetMessage(msg, addr));
    // wait for a short window
    _searchTimer = Timer(const Duration(seconds: 6), () {
      if (foundHost != null) {
        net.setPeer(foundHost!);
        setState(() { status = 'Found host: ${foundHost!.address}'; });
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => GameScreen(multiplayerController: net, startAsHost: false)));
      } else {
        setState(() { status = 'No host found. Try hosting.'; });
        net.stop();
      }
    });
  }

  void _onNetMessage(String msg, InternetAddress addr) {
    try {
      final j = jsonDecode(msg) as Map<String, dynamic>;
      final cmd = j['cmd'];
      if (cmd == 'discover') {
        // If user is hosting this socket (hostGame called), UI moved; but in lobby hostGame route we redirect to GameScreen. Keep simple.
      } else if (cmd == 'accept') {
        // host accepted discovery
        foundHost = addr;
      }
    } catch (e) {
      // ignore
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Multiplayer Lobby')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(status, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 18),
              ElevatedButton.icon(onPressed: hostGame, icon: const Icon(Icons.wifi_tethering), label: const Text('Host Game')),
              const SizedBox(height: 12),
              ElevatedButton.icon(onPressed: findGame, icon: const Icon(Icons.share), label: const Text('Find Game')),
              const SizedBox(height: 12),
              ElevatedButton.icon(onPressed: () { Navigator.pop(context); }, icon: const Icon(Icons.arrow_back), label: const Text('Back')),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------ Main Game Screen ------------------
class GameScreen extends StatefulWidget {
  final UdpController? multiplayerController;
  final bool startAsHost;
  const GameScreen({super.key, this.multiplayerController, this.startAsHost = false});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late GameState state;
  late SharedPreferences prefs;
  final Random rng = Random();
  UdpController? net;
  String netStatus = 'Not connected';
  StreamSubscription? _netSub;

  @override
  void initState() {
    super.initState();
    state = GameState.initial();
    _init();
  }

  Future<void> _init() async {
    prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('whot_save');
    if (saved != null) {
      try {
        state = GameState.decode(saved);
      } catch (e) {
        state = GameState.initial();
      }
    }
    // multiplayer controller passed from lobby
    net = widget.multiplayerController;

    if (net != null) {
      // set handlers
      net!.onMessage = _onNetMsg;
      if (widget.startAsHost) {
        // mark as multiplayer host
        state.isMultiplayer = true;
        state.isHost = true;
        state.playerTurn = true; // host starts
        netStatus = 'Hosting';
        // when discoverer arrives they'll send accept and sync
      } else {
        state.isMultiplayer = true;
        state.isHost = false;
        netStatus = 'Joined (searching for host)';
      }
    }

    if (state.deck.isEmpty) {
      _newGame(multiplayer: state.isMultiplayer, host: state.isHost);
    }

    setState(() {});
  }

  void _buildDeck() {
    state.deck.clear();
    for (var shape in [WhotShape.circle, WhotShape.cross, WhotShape.star, WhotShape.triangle, WhotShape.square]) {
      for (int n = 1; n <= 14; n++) state.deck.add(CardModel(shape, n));
    }
    for (int i = 0; i < 5; i++) state.deck.add(CardModel(WhotShape.whot, 20));
  }

  void _shuffle(List list) {
    for (int i = list.length - 1; i > 0; i--) {
      int j = rng.nextInt(i + 1);
      final tmp = list[i];
      list[i] = list[j];
      list[j] = tmp;
    }
  }

  CardModel _draw() {
    if (state.deck.isEmpty) {
      final top = state.discard.removeLast();
      state.deck = [...state.discard];
      state.discard = [top];
      _shuffle(state.deck);
    }
    return state.deck.removeLast();
  }

  void _newGame({bool multiplayer = false, bool host = false}) {
    state = GameState.initial();
    state.isMultiplayer = multiplayer;
    state.isHost = host;
    _buildDeck();
    _shuffle(state.deck);
    for (int i = 0; i < 6; i++) {
      state.playerHand.add(_draw());
      state.opponentHand.add(_draw()); // opponentHand stored but in multiplayer opponent's cards should remain hidden
    }
    state.discard.add(_draw());
    state.playerTurn = true;
    state.winner = null;
    _save();
    setState(() {});
  }

  bool _isValid(CardModel card, CardModel top) {
    if (card.shape == WhotShape.whot) return true;
    return card.shape == top.shape || card.number == top.number;
  }

  void _playCard(CardModel card) {
    final top = state.discard.last;
    if (!_isValid(card, top)) return;
    setState(() {
      state.playerHand.remove(card);
      state.discard.add(card);
      state.playerTurn = false;
      _save();
    });

    if (state.playerHand.isEmpty) {
      state.winner = 'player';
      _announceWinner('You win!');
      return;
    }

    if (state.isMultiplayer) {
      _sendStateToPeer();
    } else {
      Future.delayed(const Duration(milliseconds: 600), _computerMove);
    }
  }

  void _drawCard() {
    setState(() {
      state.playerHand.add(_draw());
      state.playerTurn = false;
      _save();
    });
    if (state.isMultiplayer) {
      _sendStateToPeer();
    } else {
      Future.delayed(const Duration(milliseconds: 600), _computerMove);
    }
  }

  void _computerMove() {
    final top = state.discard.last;
    final playable = state.opponentHand.where((c) => _isValid(c, top)).toList();
    if (playable.isNotEmpty) {
      final pick = playable.first;
      setState(() {
        state.opponentHand.remove(pick);
        state.discard.add(pick);
        state.playerTurn = true;
        _save();
      });
      if (state.opponentHand.isEmpty) {
        state.winner = 'opponent';
        _announceWinner('Computer wins');
      }
    } else {
      setState(() {
        state.opponentHand.add(_draw());
        state.playerTurn = true;
        _save();
      });
    }
  }

  Future<void> _save() async {
    final s = state.encode();
    await prefs.setString('whot_save', s);
  }

  Future<void> _clearSave() async {
    await prefs.remove('whot_save');
    _newGame(multiplayer: state.isMultiplayer, host: state.isHost);
  }

  void _announceWinner(String text) {
    showDialog(context: context, builder: (_) => AlertDialog(title: Text(text), content: const Text('Play again?'), actions: [
      TextButton(onPressed: () { Navigator.of(context).pop(); }, child: const Text('Close')),
      TextButton(onPressed: () { Navigator.of(context).pop(); _newGame(multiplayer: state.isMultiplayer, host: state.isHost); }, child: const Text('New Game')),
    ]));
  }

  // ---------------- Networking ----------------
  void _onNetMsg(String msg, InternetAddress addr) {
    try {
      final j = jsonDecode(msg) as Map<String, dynamic>;
      final cmd = j['cmd'];
      if (cmd == 'discover' && state.isHost) {
        // reply accept
        net!.setPeer(addr);
        final payload = jsonEncode({'cmd': 'accept'});
        net!.send(payload);
        netStatus = 'Peer discovered: ${addr.address}';
        setState(() {});
      } else if (cmd == 'accept' && !state.isHost) {
        // connected to host
        net!.setPeer(addr);
        netStatus = 'Connected to host: ${addr.address}';
        setState(() {});
        // send initial state to host
        _sendStateToPeer();
      } else if (cmd == 'state') {
        // incoming full state from peer
        final s = GameState.fromJson(j['state']);
        _applyPeerState(s);
      }
    } catch (e) {
      // ignore malformed
    }
  }

  void _sendStateToPeer() {
    if (net == null) return;
    // For privacy: send only counts of opponent's hand, not actual cards if desired.
    // But for this prototype we send full state for simplicity.
    final payload = jsonEncode({'cmd': 'state', 'state': state.toJson()});
    net!.send(payload);
    netStatus = 'Sent move';
    setState(() {});
  }

  void _applyPeerState(GameState incoming) {
    // Map incoming fields into local state carefully
    // Assumption: when host sends, host.playerHand is host's; guest should map host/opponent appropriately
    if (!state.isMultiplayer) return; // ignore if not in multiplayer mode

    if (state.isHost) {
      // this device is host; incoming is from guest
      // Replace discard and deck from incoming; update guest's hand into opponentHand
      state.discard = incoming.discard;
      state.deck = incoming.deck;
      // guest's playerHand is their local hand -> map to opponentHand
      state.opponentHand = incoming.playerHand;
      state.playerTurn = incoming.playerTurn;
      if (incoming.winner != null) state.winner = incoming.winner;
    } else {
      // guest receives host state: host's playerHand maps to opponentHand here
      state.discard = incoming.discard;
      state.deck = incoming.deck;
      // host sent their playerHand which is opponent's hand for guest
      state.opponentHand = incoming.playerHand;
      // guest keeps their playerHand as-is
      state.playerTurn = incoming.playerTurn;
      if (incoming.winner != null) state.winner = incoming.winner;
    }

    _save();
    netStatus = 'State synced';
    setState(() {});
  }

  Future<void> _startNetworkingAsHost() async {
    if (net == null) return;
    await net!.host((msg, addr) => _onNetMsg(msg, addr));
    state.isMultiplayer = true;
    state.isHost = true;
    netStatus = 'Hosting';
    setState(() {});
  }

  Future<void> _discoverAndJoin() async {
    if (net == null) return;
    await net!.discover((msg, addr) => _onNetMsg(msg, addr));
    netStatus = 'Searching for host...';
    setState(() {});
    // wait short time for responses (handled by lobby before navigation)
  }

  Future<void> _stopNetworking() async {
    if (net != null) await net!.stop();
    netStatus = 'Not connected';
    setState(() {});
  }

  Widget _cardWidget(CardModel card, {bool faceUp = true, double width = 92, double height = 140}) {
    final border = Border.all(color: Colors.black26, width: 2);
    final radius = BorderRadius.circular(10);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: width,
      height: height,
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: faceUp ? Colors.white : Colors.grey.shade800,
        borderRadius: radius,
        border: border,
        boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 8, offset: Offset(0, 6))],
      ),
      child: faceUp
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(card.display(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black)),
                const SizedBox(height: 8),
                Text(card.shapeName(), style: const TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            )
          : const Center(child: Icon(Icons.credit_card, color: Colors.white54, size: 32)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topCard = state.discard.isNotEmpty ? state.discard.last : null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Naija Whot'),
        actions: [
          if (!state.isMultiplayer) IconButton(onPressed: () { _newGame(multiplayer: false, host: false); }, icon: const Icon(Icons.restart_alt)),
          if (net != null) IconButton(onPressed: _stopNetworking, icon: const Icon(Icons.wifi_off)),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Opponent area
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Text(state.isMultiplayer ? 'Opponent — ${state.opponentHand.length} cards' : 'Computer — ${state.opponentHand.length} cards', style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 60,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: state.opponentHand.length,
                      itemBuilder: (_, i) => _cardWidget(state.opponentHand[i], faceUp: false, width: 54, height: 74),
                    ),
                  ),
                ],
              ),
            ),

            // Table center
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // wood-like background (gradient + noise-like pattern simulated with inner container)
                    Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF2B2A24), Color(0xFF1B1A16)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 20, offset: Offset(0, 8))],
                      ),
                    ),
                    Positioned(
                      left: 24,
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: state.playerTurn ? _drawCard : null,
                            child: _cardWidget(CardModel(WhotShape.circle, 0), faceUp: false, width: 100, height: 140),
                          ),
                          const SizedBox(height: 8),
                          Text('Deck: ${state.deck.length}', style: const TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                    Positioned(
                      right: 24,
                      child: Column(
                        children: [
                          if (topCard != null) _cardWidget(topCard, faceUp: true, width: 100, height: 140) else const SizedBox.shrink(),
                          const SizedBox(height: 8),
                          Text('Discard: ${state.discard.length}', style: const TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(8)),
                        child: Text(netStatus, style: const TextStyle(color: Colors.white70)),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Player area
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF071425),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(state.playerTurn ? 'Your Turn' : "Opponent's Turn", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      Row(
                        children: [
                          ElevatedButton(onPressed: state.playerTurn ? _drawCard : null, child: const Text('Draw')),
                          const SizedBox(width: 8),
                          ElevatedButton(onPressed: () async { await _save(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved'))); }, child: const Text('Save')),
                          const SizedBox(width: 8),
                          PopupMenuButton<String>(
                            onSelected: (v) async {
                              if (v == 'host' && net != null) {
                                await _startNetworkingAsHost();
                              } else if (v == 'discover' && net != null) {
                                await _discoverAndJoin();
                              } else if (v == 'stop' && net != null) {
                                await _stopNetworking();
                              }
                            },
                            itemBuilder: (_) => [
                              const PopupMenuItem(value: 'host', child: Text('Host (start UDP host)')),
                              const PopupMenuItem(value: 'discover', child: Text('Discover / Join host')),
                              const PopupMenuItem(value: 'stop', child: Text('Stop networking')),
                            ],
                            child: const Icon(Icons.more_vert),
                          )
                        ],
                      )
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 170,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: state.playerHand.length,
                      itemBuilder: (context, index) {
                        final card = state.playerHand[index];
                        final canPlay = state.playerTurn && _isValid(card, state.discard.last);
                        return GestureDetector(
                          onTap: canPlay ? () => _playCard(card) : null,
                          child: Opacity(opacity: canPlay ? 1.0 : 0.6, child: _cardWidget(card, faceUp: true, width: 110, height: 160)),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

