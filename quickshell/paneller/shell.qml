// 2026-11-29 (Claude): Altı Quickshell paneli tek süreçte (RAM tasarrufu: her qs süreci ~100-150 MB).
// Paneller kendi klasörlerinde duruyor; burada yalnız bağlantılar var. Bir panel tek başına
// denenecekse: qs -c <panel-klasörü>
import Quickshell
import qs.koseler
import qs.sag
import qs.muzik
import qs.kulaklik
import qs.sol
import qs.ekran

ShellRoot {
    EkranKoseleri {}
    SagPanel {}
    MuzikPanel {}
    KulaklikPanel {}
    SolPanel {}
    EkranGoruntusu {}
}
