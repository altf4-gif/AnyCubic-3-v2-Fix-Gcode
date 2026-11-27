# kobra3_menu.ps1 - SAVE AS UTF-8 WITH BOM!
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$root    = Split-Path -Parent $MyInvocation.MyCommand.Path
$adapter = Join-Path $root 'kobra3_adapter.ps1'
$m1      = Join-Path $root 'Model1'
$m2      = Join-Path $root 'Model2'
$done    = Join-Path $m1 'done'
$errd    = Join-Path $m1 'error'
$stage   = Join-Path $m1 '_staging.tmp'
$cfgFile = Join-Path $root 'kobra3.cfg'

$L = @{
en=@{start='Start';lang='Language';interval='Check interval';suffix='File suffix';openf='Open Model2 after';beep='Sound';opennow='Open folders';exit='Exit';choose='Choose';on='ON';off='OFF';manual='Manual';random='Random 8';menu='Menu';drop='Drop .gcode into Model1';fixed='Fixed';ok='Nothing to change';err='Error';skip='Still copying, skip';saved='Saved';back='Back'}
ru=@{start='Старт';lang='Язык';interval='Интервал проверки';suffix='Суффикс файла';openf='Открывать Model2';beep='Звук';opennow='Открыть папки';exit='Выход';choose='Выбор';on='ВКЛ';off='ВЫКЛ';manual='Вручную';random='Случайные 8';menu='Меню';drop='Кидай .gcode в Model1';fixed='Исправлено';ok='Нечего менять';err='Ошибка';skip='Ещё копируется, пропуск';saved='Сохранено';back='Назад'}
uk=@{start='Старт';lang='Мова';interval='Інтервал перевірки';suffix='Суфікс файлу';openf='Відкривати Model2';beep='Звук';opennow='Відкрити папки';exit='Вихід';choose='Вибір';on='УВІМ';off='ВИМ';manual='Вручну';random='Випадкові 8';menu='Меню';drop='Кидай .gcode у Model1';fixed='Виправлено';ok='Нічого змінювати';err='Помилка';skip='Ще копіюється, пропуск';saved='Збережено';back='Назад'}
pl=@{start='Start';lang='Język';interval='Interwał sprawdzania';suffix='Sufiks pliku';openf='Otwieraj Model2';beep='Dźwięk';opennow='Otwórz foldery';exit='Wyjście';choose='Wybierz';on='WŁ';off='WYŁ';manual='Ręcznie';random='Losowe 8';menu='Menu';drop='Wrzuć .gcode do Model1';fixed='Naprawiono';ok='Nic do zmiany';err='Błąd';skip='Wciąż kopiowany, pomijam';saved='Zapisano';back='Wstecz'}
cs=@{start='Start';lang='Jazyk';interval='Interval kontroly';suffix='Přípona souboru';openf='Otevírat Model2';beep='Zvuk';opennow='Otevřít složky';exit='Konec';choose='Vyber';on='ZAP';off='VYP';manual='Ručně';random='Náhodných 8';menu='Menu';drop='Vlož .gcode do Model1';fixed='Opraveno';ok='Není co měnit';err='Chyba';skip='Stále se kopíruje, přeskočeno';saved='Uloženo';back='Zpět'}
sk=@{start='Start';lang='Jazyk';interval='Interval kontroly';suffix='Prípona súboru';openf='Otvárať Model2';beep='Zvuk';opennow='Otvoriť priečinky';exit='Koniec';choose='Vyber';on='ZAP';off='VYP';manual='Ručne';random='Náhodných 8';menu='Menu';drop='Vlož .gcode do Model1';fixed='Opravené';ok='Niet čo meniť';err='Chyba';skip='Stále sa kopíruje, preskočené';saved='Uložené';back='Späť'}
de=@{start='Start';lang='Sprache';interval='Prüfintervall';suffix='Datei-Suffix';openf='Model2 öffnen';beep='Ton';opennow='Ordner öffnen';exit='Ende';choose='Wahl';on='AN';off='AUS';manual='Manuell';random='Zufällig 8';menu='Menü';drop='.gcode in Model1 legen';fixed='Repariert';ok='Nichts zu ändern';err='Fehler';skip='Kopiert noch, übersprungen';saved='Gespeichert';back='Zurück'}
fr=@{start='Démarrer';lang='Langue';interval='Intervalle de contrôle';suffix='Suffixe du fichier';openf='Ouvrir Model2';beep='Son';opennow='Ouvrir les dossiers';exit='Quitter';choose='Choix';on='OUI';off='NON';manual='Manuel';random='Aléatoire 8';menu='Menu';drop='Déposez .gcode dans Model1';fixed='Corrigé';ok='Rien à changer';err='Erreur';skip='Copie en cours, ignoré';saved='Enregistré';back='Retour'}
es=@{start='Iniciar';lang='Idioma';interval='Intervalo de chequeo';suffix='Sufijo de archivo';openf='Abrir Model2';beep='Sonido';opennow='Abrir carpetas';exit='Salir';choose='Elige';on='SÍ';off='NO';manual='Manual';random='Aleatorio 8';menu='Menú';drop='Deja .gcode en Model1';fixed='Corregido';ok='Nada que cambiar';err='Error';skip='Aún copiando, omitido';saved='Guardado';back='Atrás'}
pt=@{start='Iniciar';lang='Idioma';interval='Intervalo de verificação';suffix='Sufixo do arquivo';openf='Abrir Model2';beep='Som';opennow='Abrir pastas';exit='Sair';choose='Escolha';on='SIM';off='NÃO';manual='Manual';random='Aleatório 8';menu='Menu';drop='Coloque .gcode na Model1';fixed='Corrigido';ok='Nada a alterar';err='Erro';skip='Ainda copiando, ignorado';saved='Salvo';back='Voltar'}
it=@{start='Avvia';lang='Lingua';interval='Intervallo di controllo';suffix='Suffisso file';openf='Apri Model2';beep='Suono';opennow='Apri cartelle';exit='Esci';choose='Scegli';on='SÌ';off='NO';manual='Manuale';random='Casuale 8';menu='Menu';drop='Metti .gcode in Model1';fixed='Corretto';ok='Nulla da cambiare';err='Errore';skip='Copia in corso, saltato';saved='Salvato';back='Indietro'}
nl=@{start='Start';lang='Taal';interval='Controle-interval';suffix='Bestandsachtervoegsel';openf='Model2 openen';beep='Geluid';opennow='Mappen openen';exit='Afsluiten';choose='Kies';on='AAN';off='UIT';manual='Handmatig';random='Willekeurig 8';menu='Menu';drop='Zet .gcode in Model1';fixed='Gerepareerd';ok='Niets te wijzigen';err='Fout';skip='Kopieert nog, overgeslagen';saved='Opgeslagen';back='Terug'}
sv=@{start='Start';lang='Språk';interval='Kontrollintervall';suffix='Filsuffix';openf='Öppna Model2';beep='Ljud';opennow='Öppna mappar';exit='Avsluta';choose='Välj';on='PÅ';off='AV';manual='Manuell';random='Slump 8';menu='Meny';drop='Lägg .gcode i Model1';fixed='Fixad';ok='Inget att ändra';err='Fel';skip='Kopieras fortfarande, hoppas över';saved='Sparat';back='Tillbaka'}
no=@{start='Start';lang='Språk';interval='Sjekkintervall';suffix='Filsuffiks';openf='Åpne Model2';beep='Lyd';opennow='Åpne mapper';exit='Avslutt';choose='Velg';on='PÅ';off='AV';manual='Manuell';random='Tilfeldig 8';menu='Meny';drop='Legg .gcode i Model1';fixed='Fikset';ok='Ingenting å endre';err='Feil';skip='Kopieres fortsatt, hopper over';saved='Lagret';back='Tilbake'}
da=@{start='Start';lang='Sprog';interval='Kontrolinterval';suffix='Filsuffiks';openf='Åbn Model2';beep='Lyd';opennow='Åbn mapper';exit='Afslut';choose='Vælg';on='TIL';off='FRA';manual='Manuel';random='Tilfældig 8';menu='Menu';drop='Læg .gcode i Model1';fixed='Rettet';ok='Intet at ændre';err='Fejl';skip='Kopierer stadig, springer over';saved='Gemt';back='Tilbage'}
fi=@{start='Aloita';lang='Kieli';interval='Tarkistusväli';suffix='Tiedostopääte';openf='Avaa Model2';beep='Ääni';opennow='Avaa kansiot';exit='Poistu';choose='Valitse';on='PÄÄLLÄ';off='POIS';manual='Manuaalinen';random='Satunnainen 8';menu='Valikko';drop='Laita .gcode kansioon Model1';fixed='Korjattu';ok='Ei muutettavaa';err='Virhe';skip='Kopioi yhä, ohitettu';saved='Tallennettu';back='Takaisin'}
tr=@{start='Başlat';lang='Dil';interval='Kontrol aralığı';suffix='Dosya son eki';openf='Model2 aç';beep='Ses';opennow='Klasörleri aç';exit='Çıkış';choose='Seç';on='AÇIK';off='KAPALI';manual='Manuel';random='Rastgele 8';menu='Menü';drop='.gcode dosyasını Model1 içine at';fixed='Düzeltildi';ok='Değişecek bir şey yok';err='Hata';skip='Hâlâ kopyalanıyor, atlandı';saved='Kaydedildi';back='Geri'}
el=@{start='Έναρξη';lang='Γλώσσα';interval='Διάστημα ελέγχου';suffix='Κατάληξη αρχείου';openf='Άνοιγμα Model2';beep='Ήχος';opennow='Άνοιγμα φακέλων';exit='Έξοδος';choose='Επιλογή';on='ΝΑΙ';off='ΟΧΙ';manual='Χειροκίνητα';random='Τυχαία 8';menu='Μενού';drop='Ρίξε .gcode στο Model1';fixed='Διορθώθηκε';ok='Τίποτα για αλλαγή';err='Σφάλμα';skip='Ακόμη αντιγράφεται, παράλειψη';saved='Αποθηκεύτηκε';back='Πίσω'}
ro=@{start='Start';lang='Limbă';interval='Interval de verificare';suffix='Sufix fișier';openf='Deschide Model2';beep='Sunet';opennow='Deschide foldere';exit='Ieșire';choose='Alege';on='PORNIT';off='OPRIT';manual='Manual';random='Aleator 8';menu='Meniu';drop='Pune .gcode în Model1';fixed='Corectat';ok='Nimic de schimbat';err='Eroare';skip='Încă se copiază, omis';saved='Salvat';back='Înapoi'}
hu=@{start='Indítás';lang='Nyelv';interval='Ellenőrzési időköz';suffix='Fájlvégződés';openf='Model2 megnyitása';beep='Hang';opennow='Mappák megnyitása';exit='Kilépés';choose='Válassz';on='BE';off='KI';manual='Kézi';random='Véletlen 8';menu='Menü';drop='Tedd a .gcode-ot a Model1-be';fixed='Javítva';ok='Nincs mit változtatni';err='Hiba';skip='Még másolódik, kihagyva';saved='Mentve';back='Vissza'}
bg=@{start='Старт';lang='Език';interval='Интервал на проверка';suffix='Суфикс на файла';openf='Отваряй Model2';beep='Звук';opennow='Отвори папките';exit='Изход';choose='Избор';on='ВКЛ';off='ИЗКЛ';manual='Ръчно';random='Случайни 8';menu='Меню';drop='Пусни .gcode в Model1';fixed='Поправено';ok='Няма какво да се променя';err='Грешка';skip='Още се копира, пропуснато';saved='Запазено';back='Назад'}
sr=@{start='Старт';lang='Језик';interval='Интервал провере';suffix='Суфикс фајла';openf='Отварај Model2';beep='Звук';opennow='Отвори фасцикле';exit='Излаз';choose='Избор';on='УКЉ';off='ИСКЉ';manual='Ручно';random='Насумично 8';menu='Мени';drop='Убаци .gcode у Model1';fixed='Исправљено';ok='Нема шта да се мења';err='Грешка';skip='Још се копира, прескочено';saved='Сачувано';back='Назад'}
hr=@{start='Start';lang='Jezik';interval='Interval provjere';suffix='Sufiks datoteke';openf='Otvori Model2';beep='Zvuk';opennow='Otvori mape';exit='Izlaz';choose='Odaberi';on='UKLJ';off='ISKLJ';manual='Ručno';random='Nasumično 8';menu='Izbornik';drop='Ubaci .gcode u Model1';fixed='Popravljeno';ok='Ništa za promijeniti';err='Greška';skip='Još se kopira, preskočeno';saved='Spremljeno';back='Natrag'}
sl=@{start='Zaženi';lang='Jezik';interval='Interval preverjanja';suffix='Pripona datoteke';openf='Odpri Model2';beep='Zvok';opennow='Odpri mape';exit='Izhod';choose='Izberi';on='VKLOP';off='IZKLOP';manual='Ročno';random='Naključno 8';menu='Meni';drop='Vrzi .gcode v Model1';fixed='Popravljeno';ok='Nič za spremeniti';err='Napaka';skip='Še kopira, preskočeno';saved='Shranjeno';back='Nazaj'}
lt=@{start='Pradėti';lang='Kalba';interval='Tikrinimo intervalas';suffix='Failo priesaga';openf='Atidaryti Model2';beep='Garsas';opennow='Atidaryti aplankus';exit='Išeiti';choose='Pasirink';on='ĮJUNGTA';off='IŠJUNGTA';manual='Rankiniu';random='Atsitiktiniai 8';menu='Meniu';drop='Įdėk .gcode į Model1';fixed='Pataisyta';ok='Nėra ką keisti';err='Klaida';skip='Dar kopijuojama, praleista';saved='Išsaugota';back='Atgal'}
lv=@{start='Sākt';lang='Valoda';interval='Pārbaudes intervāls';suffix='Faila piedēklis';openf='Atvērt Model2';beep='Skaņa';opennow='Atvērt mapes';exit='Iziet';choose='Izvēlies';on='IESL';off='IZSL';manual='Manuāli';random='Nejauši 8';menu='Izvēlne';drop='Ieliec .gcode Model1';fixed='Labots';ok='Nav ko mainīt';err='Kļūda';skip='Vēl kopējas, izlaists';saved='Saglabāts';back='Atpakaļ'}
et=@{start='Start';lang='Keel';interval='Kontrolli intervall';suffix='Faili järelliide';openf='Ava Model2';beep='Heli';opennow='Ava kaustad';exit='Välju';choose='Vali';on='SEES';off='VÄLJAS';manual='Käsitsi';random='Juhuslik 8';menu='Menüü';drop='Pane .gcode kausta Model1';fixed='Parandatud';ok='Pole midagi muuta';err='Viga';skip='Veel kopeeritakse, vahele jäetud';saved='Salvestatud';back='Tagasi'}
zh=@{start='启动';lang='语言';interval='检查间隔';suffix='文件后缀';openf='处理后打开Model2';beep='提示音';opennow='打开文件夹';exit='退出';choose='请选择';on='开';off='关';manual='手动';random='随机8位';menu='菜单';drop='把 .gcode 放入 Model1';fixed='已修复';ok='无需更改';err='错误';skip='仍在复制，跳过';saved='已保存';back='返回'}
ja=@{start='開始';lang='言語';interval='チェック間隔';suffix='ファイル接尾辞';openf='処理後にModel2を開く';beep='サウンド';opennow='フォルダーを開く';exit='終了';choose='選択';on='オン';off='オフ';manual='手動';random='ランダム8';menu='メニュー';drop='.gcodeをModel1へ';fixed='修正済み';ok='変更なし';err='エラー';skip='コピー中、スキップ';saved='保存しました';back='戻る'}
ko=@{start='시작';lang='언어';interval='검사 주기';suffix='파일 접미사';openf='처리 후 Model2 열기';beep='소리';opennow='폴더 열기';exit='종료';choose='선택';on='켜짐';off='꺼짐';manual='수동';random='무작위 8';menu='메뉴';drop='.gcode를 Model1에 넣으세요';fixed='수정됨';ok='변경 사항 없음';err='오류';skip='복사 중, 건너뜀';saved='저장됨';back='뒤로'}
vi=@{start='Bắt đầu';lang='Ngôn ngữ';interval='Chu kỳ kiểm tra';suffix='Hậu tố tệp';openf='Mở Model2 sau xử lý';beep='Âm thanh';opennow='Mở thư mục';exit='Thoát';choose='Chọn';on='BẬT';off='TẮT';manual='Thủ công';random='Ngẫu nhiên 8';menu='Menu';drop='Thả .gcode vào Model1';fixed='Đã sửa';ok='Không cần thay đổi';err='Lỗi';skip='Đang sao chép, bỏ qua';saved='Đã lưu';back='Quay lại'}
th=@{start='เริ่ม';lang='ภาษา';interval='ช่วงเวลาตรวจสอบ';suffix='ส่วนต่อท้ายไฟล์';openf='เปิด Model2 หลังทำเสร็จ';beep='เสียง';opennow='เปิดโฟลเดอร์';exit='ออก';choose='เลือก';on='เปิด';off='ปิด';manual='ด้วยตนเอง';random='สุ่ม 8';menu='เมนู';drop='วาง .gcode ใน Model1';fixed='แก้ไขแล้ว';ok='ไม่มีอะไรต้องแก้';err='ข้อผิดพลาด';skip='กำลังคัดลอก ข้าม';saved='บันทึกแล้ว';back='กลับ'}
id=@{start='Mulai';lang='Bahasa';interval='Interval pemeriksaan';suffix='Akhiran file';openf='Buka Model2 setelah selesai';beep='Suara';opennow='Buka folder';exit='Keluar';choose='Pilih';on='AKTIF';off='MATI';manual='Manual';random='Acak 8';menu='Menu';drop='Taruh .gcode di Model1';fixed='Diperbaiki';ok='Tidak ada yang diubah';err='Kesalahan';skip='Masih menyalin, dilewati';saved='Tersimpan';back='Kembali'}
hi=@{start='शुरू';lang='भाषा';interval='जाँच अंतराल';suffix='फ़ाइल प्रत्यय';openf='प्रोसेस के बाद Model2 खोलें';beep='ध्वनि';opennow='फ़ोल्डर खोलें';exit='बाहर';choose='चुनें';on='चालू';off='बंद';manual='मैन्युअल';random='यादृच्छिक 8';menu='मेनू';drop='.gcode को Model1 में डालें';fixed='ठीक किया';ok='बदलने को कुछ नहीं';err='त्रुटि';skip='अभी कॉपी हो रहा, छोड़ा';saved='सहेजा';back='वापस'}
ar=@{start='بدء';lang='اللغة';interval='فترة الفحص';suffix='لاحقة الملف';openf='فتح Model2 بعد المعالجة';beep='صوت';opennow='فتح المجلدات';exit='خروج';choose='اختر';on='تشغيل';off='إيقاف';manual='يدوي';random='عشوائي 8';menu='القائمة';drop='ضع .gcode في Model1';fixed='تم الإصلاح';ok='لا شيء للتغيير';err='خطأ';skip='ما زال ينسخ، تم التخطي';saved='تم الحفظ';back='رجوع'}
he=@{start='התחל';lang='שפה';interval='מרווח בדיקה';suffix='סיומת קובץ';openf='פתח Model2 אחרי עיבוד';beep='צליל';opennow='פתח תיקיות';exit='יציאה';choose='בחר';on='פעיל';off='כבוי';manual='ידני';random='אקראי 8';menu='תפריט';drop='שים .gcode ב-Model1';fixed='תוקן';ok='אין מה לשנות';err='שגיאה';skip='עדיין מועתק, דולג';saved='נשמר';back='חזרה'}
}

$names = [ordered]@{en='English';ru='Русский';uk='Українська';pl='Polski';cs='Čeština';sk='Slovenčina';de='Deutsch';fr='Français';es='Español';pt='Português';it='Italiano';nl='Nederlands';sv='Svenska';no='Norsk';da='Dansk';fi='Suomi';tr='Türkçe';el='Ελληνικά';ro='Română';hu='Magyar';bg='Български';sr='Српски';hr='Hrvatski';sl='Slovenščina';lt='Lietuvių';lv='Latviešu';et='Eesti';zh='中文';ja='日本語';ko='한국어';vi='Tiếng Việt';th='ไทย';id='Bahasa Indonesia';hi='हिन्दी';ar='العربية';he='עברית'}

# --- config ---
$cfg = @{ lang='ru'; interval=60; suffix='fixed'; open=1; beep=0 }
if (Test-Path $cfgFile) {
    Get-Content $cfgFile | ForEach-Object {
        $p = $_ -split '=', 2
        if ($p.Count -eq 2) { $cfg[$p[0]] = $p[1] }
    }
}
if (-not $L.ContainsKey($cfg.lang)) { $cfg.lang = 'en' }
function SaveCfg { ($cfg.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }) | Set-Content -Path $cfgFile -Encoding ASCII }
function T($k) { $v = $L[$cfg.lang][$k]; if ($v) { $v } else { $L['en'][$k] } }
function OnOff($v) { if ("$v" -eq '1') { T 'on' } else { T 'off' } }
function IvlLabel { switch ("$($cfg.interval)") { '3'{'3 s'} '60'{'1 min'} '300'{'5 min'} '600'{'10 min'} default { T 'manual' } } }
function SufLabel { if ($cfg.suffix -eq 'random') { T 'random' } else { '_fixed' } }
function Rand8 { -join (1..8 | ForEach-Object { 'abcdefghijklmnopqrstuvwxyz0123456789'[(Get-Random -Maximum 36)] }) }

foreach ($d in $m1, $m2, $done, $errd) { if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d | Out-Null } }
if (Test-Path $stage) { Move-Item $stage (Join-Path $errd 'recovered.gcode') -Force }
if (-not (Test-Path $adapter)) { Write-Host 'kobra3_adapter.ps1 not found!' -ForegroundColor Red; Read-Host; exit 30 }

# --- watcher ---
function Watch {
    Clear-Host
    Write-Host ('Model1 -> Model2   |   M = ' + (T 'menu')) -ForegroundColor Cyan
    Write-Host (T 'drop')
    if ("$($cfg.open)" -eq '1') { Invoke-Item $m1 }
    while ($true) {
        $did = $false; $bad = $false
        Get-ChildItem -Path $m1 -Filter *.gcode -File | ForEach-Object {
            $base = $_.BaseName
            try { [IO.File]::Move($_.FullName, $stage) }
            catch { Write-Host ((T 'skip') + ': ' + $base) -ForegroundColor Yellow; return }
            $suf  = if ($cfg.suffix -eq 'random') { '_' + (Rand8) } else { '_fixed' }
            $dest = Join-Path $m2 ($base + $suf + '.gcode')
            Copy-Item $stage $dest -Force
            & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $adapter $dest | Out-Host
            $rc = $LASTEXITCODE
            if ($rc -eq 30) {
                Move-Item $stage (Join-Path $errd ($base + '.gcode')) -Force
                Write-Host ((T 'err') + ': ' + $base) -ForegroundColor Red
                $bad = $true
            } else {
                Move-Item $stage (Join-Path $done ($base + '.gcode')) -Force
                if ($rc -eq 10) { Write-Host ((T 'fixed') + ': ' + $base + $suf + '.gcode') -ForegroundColor Green }
                else            { Write-Host ((T 'ok')    + ': ' + $base) -ForegroundColor Yellow }
                $did = $true
            }
        }
        if ($did -or $bad) {
            if ("$($cfg.beep)" -eq '1') { [Console]::Beep(880,150); [Console]::Beep(1100,150) }
            if ("$($cfg.open)" -eq '1' -and $did) { Invoke-Item $m2 }
        }
        if ("$($cfg.interval)" -eq '0') {
            $a = Read-Host ('Enter = ' + (T 'start') + ' / M = ' + (T 'menu'))
            if ($a -match '^(m|ь)$') { return }
        } else {
            $sw = [Diagnostics.Stopwatch]::StartNew()
            while ($sw.Elapsed.TotalSeconds -lt [int]$cfg.interval) {
                if ([Console]::KeyAvailable) {
                    $k = [Console]::ReadKey($true)
                    if ($k.KeyChar -match 'm|ь') { return }
                    break
                }
                Start-Sleep -Milliseconds 200
            }
        }
    }
}

# --- main menu ---
while ($true) {
    Clear-Host
    Write-Host '==== Kobra 3 / 3 v2 G-code ====' -ForegroundColor Cyan
    Write-Host ('1. ' + (T 'start'))
    Write-Host ('2. ' + (T 'lang')     + ' : ' + $names[$cfg.lang])
    Write-Host ('3. ' + (T 'interval') + ' : ' + (IvlLabel))
    Write-Host ('4. ' + (T 'suffix')   + ' : ' + (SufLabel))
    Write-Host ('5. ' + (T 'openf')    + ' : ' + (OnOff $cfg.open))
    Write-Host ('6. ' + (T 'beep')     + ' : ' + (OnOff $cfg.beep))
    Write-Host ('7. ' + (T 'opennow'))
    Write-Host ('0. ' + (T 'exit'))
    $c = Read-Host (T 'choose')
    switch ($c) {
        '1' { Watch }
        '2' {
            Clear-Host
            $keys = @($names.Keys); $i = 0
            foreach ($k in $keys) { $i++; Write-Host ('{0,2}. {1}' -f $i, $names[$k]) }
            Write-Host ' 0. <<<'
            $n = Read-Host (T 'choose')
            if ($n -match '^\d+$' -and [int]$n -ge 1 -and [int]$n -le $keys.Count) {
                $cfg.lang = $keys[[int]$n - 1]; SaveCfg
                Write-Host (T 'saved') -ForegroundColor Green; Start-Sleep -Milliseconds 700
            }
        }
        '3' {
            Clear-Host
            Write-Host '1. 3 s'; Write-Host '2. 1 min'; Write-Host '3. 5 min'; Write-Host '4. 10 min'
            Write-Host ('5. ' + (T 'manual')); Write-Host '0. <<<'
            switch (Read-Host (T 'choose')) {
                '1' { $cfg.interval = 3 }   '2' { $cfg.interval = 60 }
                '3' { $cfg.interval = 300 } '4' { $cfg.interval = 600 }
                '5' { $cfg.interval = 0 }
            }
            SaveCfg
        }
        '4' { if ($cfg.suffix -eq 'random') { $cfg.suffix = 'fixed' } else { $cfg.suffix = 'random' }; SaveCfg }
        '5' { if ("$($cfg.open)" -eq '1') { $cfg.open = 0 } else { $cfg.open = 1 }; SaveCfg }
        '6' { if ("$($cfg.beep)" -eq '1') { $cfg.beep = 0 } else { $cfg.beep = 1 }; SaveCfg }
        '7' { Invoke-Item $m1; Invoke-Item $m2 }
        '0' { exit 0 }
    }
}