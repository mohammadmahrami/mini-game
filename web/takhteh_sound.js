// Lightweight Web Audio API synthesizer for authentic wooden Persian Backgammon sounds.
// Includes iOS Safari first-touch unlock so audio works cleanly on iPhone & iPad.
(function () {
  var ctx = null;
  var unlocked = false;

  function ensureContext() {
    if (!ctx) {
      var AudioCtx = window.AudioContext || window.webkitAudioContext;
      if (!AudioCtx) return null;
      ctx = new AudioCtx();
    }
    if (ctx.state === 'suspended') {
      ctx.resume().catch(function () {});
    }
    return ctx;
  }

  function unlockAudio() {
    try {
      var audio = ensureContext();
      if (!audio) return;
      // Play a silent 1-sample buffer inside the user gesture to unlock iOS Safari AudioContext.
      var buffer = audio.createBuffer(1, 1, 22050);
      var source = audio.createBufferSource();
      source.buffer = buffer;
      source.connect(audio.destination);
      if (source.start) {
        source.start(0);
      } else if (source.noteOn) {
        source.noteOn(0);
      }
      if (audio.state === 'running') {
        unlocked = true;
        detachUnlockListeners();
      }
    } catch (_) {}
  }

  function detachUnlockListeners() {
    window.removeEventListener('touchstart', unlockAudio, true);
    window.removeEventListener('touchend', unlockAudio, true);
    window.removeEventListener('pointerdown', unlockAudio, true);
    window.removeEventListener('click', unlockAudio, true);
  }

  // Listen for the first user gesture on capture phase (iOS Safari requirement).
  window.addEventListener('touchstart', unlockAudio, { passive: true, capture: true });
  window.addEventListener('touchend', unlockAudio, { passive: true, capture: true });
  window.addEventListener('pointerdown', unlockAudio, { passive: true, capture: true });
  window.addEventListener('click', unlockAudio, { passive: true, capture: true });

  // Re-resume cleanly when returning from background on iOS.
  document.addEventListener('visibilitychange', function () {
    if (document.visibilityState === 'visible' && ctx && ctx.state === 'suspended') {
      ctx.resume().catch(function () {});
    }
  });

  function playWoodTap(audio, startTime, freqStart, freqEnd, gainPeak, duration) {
    var osc = audio.createOscillator();
    var gain = audio.createGain();
    osc.type = 'triangle';
    osc.frequency.setValueAtTime(freqStart, startTime);
    osc.frequency.exponentialRampToValueAtTime(freqEnd, startTime + duration);

    gain.gain.setValueAtTime(0.0001, startTime);
    gain.gain.linearRampToValueAtTime(gainPeak, startTime + 0.004);
    gain.gain.exponentialRampToValueAtTime(0.0001, startTime + duration);

    osc.connect(gain);
    gain.connect(audio.destination);
    osc.start(startTime);
    osc.stop(startTime + duration + 0.01);

    // Short filtered wooden click transient
    var bufferSize = Math.floor(audio.sampleRate * 0.018);
    var noiseBuffer = audio.createBuffer(1, bufferSize, audio.sampleRate);
    var data = noiseBuffer.getChannelData(0);
    for (var i = 0; i < bufferSize; i++) {
      data[i] = (Math.random() * 2 - 1) * Math.exp(-i / (bufferSize * 0.28));
    }
    var noise = audio.createBufferSource();
    noise.buffer = noiseBuffer;

    var filter = audio.createBiquadFilter();
    filter.type = 'bandpass';
    filter.frequency.setValueAtTime(freqStart * 2.4, startTime);
    filter.Q.setValueAtTime(2.2, startTime);

    var nGain = audio.createGain();
    nGain.gain.setValueAtTime(gainPeak * 0.75, startTime);
    nGain.gain.exponentialRampToValueAtTime(0.0001, startTime + 0.02);

    noise.connect(filter);
    filter.connect(nGain);
    nGain.connect(audio.destination);
    noise.start(startTime);
  }

  function playTone(audio, startTime, freq, gainPeak, duration) {
    var osc = audio.createOscillator();
    var gain = audio.createGain();
    osc.type = 'sine';
    osc.frequency.setValueAtTime(freq, startTime);
    gain.gain.setValueAtTime(0.0001, startTime);
    gain.gain.linearRampToValueAtTime(gainPeak, startTime + 0.008);
    gain.gain.exponentialRampToValueAtTime(0.0001, startTime + duration);
    osc.connect(gain);
    gain.connect(audio.destination);
    osc.start(startTime);
    osc.stop(startTime + duration + 0.02);
  }

  window.takhtehPlaySound = function (type) {
    try {
      if (!unlocked) unlockAudio();
      var audio = ensureContext();
      if (!audio) return;
      var now = audio.currentTime;

      if (type === 'move') {
        playWoodTap(audio, now, 410, 195, 0.34, 0.068);
      } else if (type === 'dice') {
        playWoodTap(audio, now, 1180, 520, 0.24, 0.038);
        playWoodTap(audio, now + 0.045, 960, 440, 0.22, 0.038);
        playWoodTap(audio, now + 0.092, 1320, 610, 0.18, 0.036);
        playWoodTap(audio, now + 0.138, 860, 390, 0.14, 0.042);
      } else if (type === 'hit') {
        playWoodTap(audio, now, 540, 165, 0.44, 0.085);
        playWoodTap(audio, now + 0.034, 720, 260, 0.3, 0.065);
      } else if (type === 'bearOff') {
        playWoodTap(audio, now, 480, 250, 0.26, 0.06);
        playTone(audio, now + 0.02, 587.33, 0.14, 0.14);
        playTone(audio, now + 0.075, 880.0, 0.12, 0.16);
      } else if (type === 'undo') {
        playWoodTap(audio, now, 300, 170, 0.22, 0.05);
      } else if (type === 'win') {
        playTone(audio, now, 523.25, 0.16, 0.22);
        playTone(audio, now + 0.09, 659.25, 0.16, 0.24);
        playTone(audio, now + 0.18, 783.99, 0.2, 0.34);
      }
    } catch (_) {}
  };
})();
