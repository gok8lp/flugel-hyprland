// Ekranın dört dış köşesini siyah ve kavisli gösterir.
// Kavisi değiştirmek için "yaricap" değerini düzenleyin (piksel).
import QtQuick
import Quickshell

Scope {
    id: kok
    property int yaricap: 22

    Variants {
        model: Quickshell.screens
        delegate: Component {
            Scope {
                id: ekran
                required property var modelData
                Kose { screen: ekran.modelData; ust: true;  sol: true;  yaricap: kok.yaricap }
                Kose { screen: ekran.modelData; ust: true;  sol: false; yaricap: kok.yaricap }
                Kose { screen: ekran.modelData; ust: false; sol: true;  yaricap: kok.yaricap }
                Kose { screen: ekran.modelData; ust: false; sol: false; yaricap: kok.yaricap }
            }
        }
    }
}
