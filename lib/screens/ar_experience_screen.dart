import 'dart:async';
import 'dart:io';

import 'package:ar_flutter_plugin_plus/ar_flutter_plugin_plus.dart';
import 'package:ar_flutter_plugin_plus/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin_plus/datatypes/hittest_result_types.dart';
import 'package:ar_flutter_plugin_plus/datatypes/node_types.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_location_manager.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin_plus/models/ar_anchor.dart';
import 'package:ar_flutter_plugin_plus/models/ar_hittest_result.dart';
import 'package:ar_flutter_plugin_plus/models/ar_node.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vector_math/vector_math_64.dart' hide Colors;

import '../data/ar_fish_placement.dart';
import '../data/fish_model_assets.dart';
import '../models/crew_role.dart';
import '../models/fish_species.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/fish_info_sheet.dart';
import '../widgets/puzzle_panel.dart';
import 'qr_scanner_screen.dart';

/// Adım 2: ARCore (Android) / ARKit (iOS) — düzleme dokunarak 3D balık yerleştir.
class ArExperienceScreen extends StatefulWidget {
  const ArExperienceScreen({super.key});

  @override
  State<ArExperienceScreen> createState() => _ArExperienceScreenState();
}

class _ArExperienceScreenState extends State<ArExperienceScreen> {
  ARSessionManager? _arSessionManager;
  ARObjectManager? _arObjectManager;
  ARAnchorManager? _arAnchorManager;

  ARPlaneAnchor? _planeAnchor;
  ARNode? _activeArNode;
  final Map<String, FishSpecies> _nodeFishByName = {};

  int _glbFishIndex = 0;
  Timer? _glbSequenceTimer;
  bool _anchorPlaced = false;
  bool _placingFish = false;

  static const _glbRevealInterval = Duration(seconds: 5);

  @override
  void dispose() {
    _glbSequenceTimer?.cancel();
    if (_activeArNode != null) {
      _arObjectManager?.removeNode(_activeArNode!);
    }
    if (_planeAnchor != null) {
      _arAnchorManager?.removeAnchor(_planeAnchor!);
    }
    _arSessionManager?.dispose();
    super.dispose();
  }

  List<FishSpecies> get _glbFish {
    final game = context.read<GameProvider>();
    return game.stationFish
        .where((f) => FishModelAssets.hasModel(f.id))
        .toList();
  }

  Future<void> _onFishSelected(FishSpecies fish) async {
    final game = context.read<GameProvider>();
    final role = game.playerRole;

    if (role == CrewRole.gozcu) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gözcü: Biyoloğa balığı bildir!')),
      );
      return;
    }

    if (role != CrewRole.biyolog && role != CrewRole.kaptan) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Keşif için Biyolog veya Kaptan rolü gerekli.')),
      );
      return;
    }

    final already = game.isFishDiscovered(fish.id);
    await showFishInfoSheet(
      context,
      fish: fish,
      isNew: !already,
      onDiscover: () async {
        if (!already) {
          final isNew = await game.discoverFish(fish);
          if (mounted && isNew) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('+25 puan kazandınız!')),
            );
          }
        }
        if (mounted) setState(() {});
      },
    );
  }

  void _onArViewCreated(
    ARSessionManager sessionManager,
    ARObjectManager objectManager,
    ARAnchorManager anchorManager,
    ARLocationManager locationManager,
  ) {
    _arSessionManager = sessionManager;
    _arObjectManager = objectManager;
    _arAnchorManager = anchorManager;

    sessionManager.onInitialize(
      showFeaturePoints: false,
      showPlanes: true,
      showWorldOrigin: false,
      handleTaps: true,
    );
    objectManager.onInitialize(
      androidScaleFactor: 0.35,
      iosScaleFactor: 0.4,
    );

    sessionManager.onPlaneOrPointTap = _onPlaneTapped;
    objectManager.onNodeTap = _onArNodeTapped;
  }

  Future<void> _onArNodeTapped(List<String> nodeNames) async {
    if (nodeNames.isEmpty) return;
    final fish = _nodeFishByName[nodeNames.first];
    if (fish != null) await _onFishSelected(fish);
  }

  Future<void> _onPlaneTapped(List<ARHitTestResult> hits) async {
    if (_anchorPlaced || _placingFish) return;

    final planeHits =
        hits.where((h) => h.type == ARHitTestResultType.plane).toList();
    if (planeHits.isEmpty) {
      _arSessionManager?.onError(
        'Düzlem bulunamadı. Yatay bir yüzeye (zemin/masa) bakın ve yavaşça hareket ettirin.',
      );
      return;
    }

    setState(() => _placingFish = true);

    final hit = planeHits.first;
    final anchor = ARPlaneAnchor(transformation: hit.worldTransform);
    final added = await _arAnchorManager?.addAnchor(anchor);
    if (added != true) {
      setState(() => _placingFish = false);
      _arSessionManager?.onError('Anchor eklenemedi. Tekrar deneyin.');
      return;
    }

    _planeAnchor = anchor;
    _anchorPlaced = true;
    _glbFishIndex = 0;

    if (mounted) {
      setState(() => _placingFish = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('AR alanı hazır! 3D balıklar sırayla görünecek.'),
          backgroundColor: AppColors.reefTeal,
        ),
      );
    }

    await _showCurrentGlbFish();
    _scheduleNextGlbFish();
  }

  Future<void> _showCurrentGlbFish() async {
    final glbFish = _glbFish;
    if (_planeAnchor == null || _arObjectManager == null) return;
    if (glbFish.isEmpty || _glbFishIndex >= glbFish.length) return;

    final fish = glbFish[_glbFishIndex];
    final modelPath = FishModelAssets.pathFor(fish.id);
    if (modelPath == null) return;

    if (_activeArNode != null) {
      _arObjectManager!.removeNode(_activeArNode!);
      _nodeFishByName.remove(_activeArNode!.name);
      _activeArNode = null;
    }

    final offset = ArFishPlacement.offsetFor(_glbFishIndex, glbFish.length);
    final scale = Vector3.all(ArFishPlacement.modelScale);
    final nodeName = 'fish_${fish.id}';

    final node = ARNode(
      name: nodeName,
      type: NodeType.localGLB,
      uri: modelPath,
      scale: scale,
      position: offset,
      data: {'fishId': fish.id},
    );

    try {
      final added = await _arObjectManager!.addNode(node, planeAnchor: _planeAnchor);
      if (added == true) {
        _activeArNode = node;
        _nodeFishByName[nodeName] = fish;
        if (mounted) setState(() {});
      } else {
        _arSessionManager?.onError('3D model eklenemedi: ${fish.name}');
      }
    } catch (e, st) {
      // Log and show the error instead of letting the native exception crash the app
      debugPrint('Error adding AR node: $e\n$st');
      _arSessionManager?.onError('AR model yüklenirken hata oluştu.');
    }
  }

  void _scheduleNextGlbFish() {
    _glbSequenceTimer?.cancel();
    final glbFish = _glbFish;
    if (glbFish.length <= 1) return;

    _glbSequenceTimer = Timer.periodic(_glbRevealInterval, (timer) async {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_glbFishIndex >= glbFish.length - 1) {
        timer.cancel();
        return;
      }
      _glbFishIndex++;
      await _showCurrentGlbFish();
    });
  }

  void _scanAnotherStation() {
    context.read<GameProvider>().clearActiveStation();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const QrScannerScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final station = game.activeStation;

    if (station == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('AR Deneyimi')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Önce bir istasyon seçin veya QR tarayın.'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute<void>(builder: (_) => const QrScannerScreen()),
                  ),
                  child: const Text('QR Tara'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (!kIsWeb && !Platform.isAndroid && !Platform.isIOS) {
      return Scaffold(
        appBar: AppBar(title: const Text('AR Deneyimi')),
        body: const Center(
          child: Text('AR yalnızca Android (ARCore) ve iOS (ARKit) cihazlarda çalışır.'),
        ),
      );
    }

    final glbFish = _glbFish;
    final emojiFish =
        game.stationFish.where((f) => !FishModelAssets.hasModel(f.id)).toList();

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          ARView(
            onARViewCreated: _onArViewCreated,
            planeDetectionConfig: PlaneDetectionConfig.horizontal,
            permissionPromptDescription:
                'ARCore/ARKit balıkları göstermek için kamera izni gerekir.',
            permissionPromptButtonText: 'İzin ver',
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        style: IconButton.styleFrom(backgroundColor: AppColors.panel),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.panel,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '📍 ${station.title} · ARCore/ARKit',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Yeni QR tara',
                        onPressed: _scanAnotherStation,
                        icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
                        style: IconButton.styleFrom(backgroundColor: AppColors.panel),
                      ),
                    ],
                  ),
                ),
                if (!_anchorPlaced)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.oceanBlue.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.reefTeal),
                      ),
                      child: const Text(
                        '1) Telefonu yatay zemine veya akvaryum önündeki düz bir alana tutun\n'
                        '2) Beyaz ızgara (düzlem) görününce ekrana dokunun\n'
                        '3) 3D balık dünyada sabitlenir — kamerayı hareket ettirerek doğrulayın',
                        style: TextStyle(color: Colors.white, fontSize: 13, height: 1.4),
                      ),
                    ),
                  ),
                if (_placingFish)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Center(
                      child: CircularProgressIndicator(color: AppColors.reefTeal),
                    ),
                  ),
                const Spacer(),
                if (_anchorPlaced && glbFish.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      '3D: ${glbFish[_glbFishIndex.clamp(0, glbFish.length - 1)].name} '
                      '(${_glbFishIndex + 1}/${glbFish.length}) — modele dokunun',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        shadows: [Shadow(blurRadius: 6, color: Colors.black)],
                      ),
                    ),
                  ),
                if (_anchorPlaced && emojiFish.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 88,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: emojiFish.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, i) {
                        final fish = emojiFish[i];
                        final found = game.isFishDiscovered(fish.id);
                        return ActionChip(
                          avatar: Text(fish.emoji, style: const TextStyle(fontSize: 22)),
                          label: Text(found ? fish.name : 'Keşfet'),
                          backgroundColor: AppColors.panel,
                          onPressed: () => _onFishSelected(fish),
                        );
                      },
                    ),
                  ),
                ],
                if (game.playerRole == CrewRole.biyolog && !game.puzzleSolved)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: PuzzlePanel(
                      puzzleType: station.puzzleType,
                      stationTitle: station.title,
                      onSolved: () => game.completePuzzle(),
                    ),
                  ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
