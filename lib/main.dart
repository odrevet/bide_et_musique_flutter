import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';

import 'services/player.dart';
import 'widgets/bide_app.dart';

const _intentChannel = MethodChannel('fr.odrevet.bide_et_musique/intents');
const _playRadioAction = 'fr.odrevet.bide_et_musique.PLAY_RADIO';

Future<void>? _playRadioFuture;

Future<void> _playRadio() => _playRadioFuture ??= _startRadio().whenComplete(
  () => _playRadioFuture = null,
);

Future<void> _startRadio() async {
  await audioHandler.customAction('set_radio_mode', <String, dynamic>{
    'radio_mode': true,
  });
  await audioHandler.play();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  JustAudioMediaKit.ensureInitialized();
  ByteData data = await PlatformAssetBundle().load(
    'assets/lets-encrypt-r3.pem',
  );
  SecurityContext.defaultContext.setTrustedCertificatesBytes(
    data.buffer.asUint8List(),
  );

  audioHandler = await AudioService.init(
    builder: () => AudioPlayerHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'fr.odrevet.bide_et_musique.channel.audio',
      androidNotificationChannelName: 'Audio playback for Bide et Musique',
      androidNotificationOngoing: true,
    ),
  );

  if (Platform.isAndroid) {
    _intentChannel.setMethodCallHandler((call) async {
      if (call.method == 'playRadio') {
        await _playRadio();
      }
    });
  }

  runApp(const BideApp());

  if (Platform.isAndroid) {
    final launchAction = await _intentChannel.invokeMethod<String>(
      'getLaunchAction',
    );
    if (launchAction == _playRadioAction) {
      await _playRadio();
    }
  }
}
