import QtQuick
import "../../components" as Local

// Copy this folder into widgets/ and add MyWidget to config.yaml.
Local.StatusLabel {
    id: root

    property string message: "Mi widget"
    text: message

    // Add import Yasb and a service here to display live system data.
}
