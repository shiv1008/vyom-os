import QtQuick
import org.kde.notificationmanager as NotificationManager

Item {
    id: bridge
    property alias notificationsModel: nModel
    property int unreadCount: nModel.count

    NotificationManager.Notifications {
        id: nModel
        showExpired: true
        showDismissed: false
        showJobs: false
        limit: 25
    }

    function dismissRow(row) {
        if (row >= 0 && row < nModel.count) {
            nModel.close(nModel.index(row, 0))
        }
    }

    function clearAll() {
        for (var i = nModel.count - 1; i >= 0; i--) {
            nModel.close(nModel.index(i, 0))
        }
    }
}
