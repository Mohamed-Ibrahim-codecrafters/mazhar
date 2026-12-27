from pathlib import Path

stage = Path('.mazhar_layout_stage')
html = stage.joinpath('index.html').read_text(encoding='utf-8')
html = html.replace('    @keyframes splash-appear', """
    #loading-clock {
      position: absolute; top: 78%; left: 50%; transform: translate(-50%, -50%);
      width: max-content; max-width: calc(100% - 32px); box-sizing: border-box;
      display: flex; flex-wrap: wrap; align-items: center; justify-content: center;
      gap: 6px 16px; padding: 10px 20px; border: 1px solid #C1A15B80;
      border-radius: 18px; color: #E2C98E; background: #092B35;
      font: 600 clamp(15px, 2.2vw, 20px) serif; direction: rtl;
    }
    #loading-clock .clock-time { direction: ltr; unicode-bidi: isolate; }
    @media (max-height: 530px) {
      #app-loading { gap: 5px; }
      #loading-clock { position: static; transform: none; padding: 4px 12px; }
    }
    @keyframes splash-appear""", 1)
html = html.replace('    <div class="credits">', """
    <div id="loading-clock" dir="rtl" aria-live="off">
      <span class="clock-greeting"></span>
      <span class="clock-time"></span>
      <span class="clock-date"></span>
    </div>
    <div class="credits">""", 1)
html = html.replace('    const splashStartedAt = performance.now();', """
    (function () {
      const clock = document.getElementById('loading-clock');
      const dateFormat = new Intl.DateTimeFormat('ar-EG-u-ca-gregory', {
        weekday: 'long', day: 'numeric', month: 'long', year: 'numeric'
      });
      function updateClock() {
        const now = new Date();
        const hour = now.getHours();
        clock.querySelector('.clock-greeting').textContent =
          hour >= 5 && hour < 12 ? 'صباح الخير' : 'مساء الخير';
        clock.querySelector('.clock-time').textContent =
          (hour % 12 || 12) + ':' + String(now.getMinutes()).padStart(2, '0') +
          (hour < 12 ? ' ص' : ' م');
        clock.querySelector('.clock-date').textContent = dateFormat.format(now);
      }
      updateClock();
      const timer = window.setInterval(updateClock, 1000);
      window.addEventListener('flutter-first-frame', function () {
        window.setTimeout(function () { window.clearInterval(timer); }, 8500);
      }, { once: true });
    })();
    const splashStartedAt = performance.now();""", 1)
stage.joinpath('index.html').write_text(html, encoding='utf-8')

f = stage / 'go_program.dart'
s = f.read_text(encoding='utf-8')
old = '''                child: Column(
                  children: [
                    Container('''
new = '''                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (constraints.maxHeight - (isWide ? 68 : 40)).clamp(0.0, double.infinity),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                    Container('''
if old not in s: raise Exception('Opening layout missing')
s = s.replace(old, new, 1)
s = s.replace('                    const SizedBox(height: 14),\n                    const BrandClock(),\n','',1)
old = '''                  ],
                ),
              ),
            ),'''
new = '''                        ],
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                          top: 24, bottom: constraints.maxHeight * .10,
                        ),
                        child: const BrandClock(),
                      ),
                    ],
                  ),
                ),
              ),
            ),'''
if old not in s: raise Exception('Closing layout missing')
s = s.replace(old, new, 1)
f.write_text(s, encoding='utf-8')

f = stage / 'brand_clock.dart'
s = f.read_text(encoding='utf-8')
s = s.replace('final foreground = widget.compact ? Colors.white : BrandColors.ink;',
              'final foreground = widget.compact ? Colors.white : BrandColors.gold;')
s = s.replace('color: BrandColors.tealSoft,','color: BrandColors.nightTeal,')
s = s.replace('border: Border.all(color: BrandColors.outline),','border: Border.all(color: BrandColors.gold),')
s = s.replace('color: widget.compact ? BrandColors.gold : BrandColors.deepTeal,','color: BrandColors.gold,')
f.write_text(s, encoding='utf-8')
