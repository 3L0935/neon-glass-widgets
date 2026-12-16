import QtQuick
import org.kde.taskmanager as TaskManager

// Is any full-screen window open, on ANY screen?
// (current activity and virtual desktop, minimized ones ignored)
// The load graph repaints in software on plasmashell's main thread; a game
// running full screen on another output still pays for it, so pause it then.
Item {
    id: watch
    property bool fullScreen: false

    function update() {
        let fs = false
        const A = TaskManager.AbstractTasksModel
        for (let i = 0; i < tasks.count; i++) {
            const t = tasks.index(i, 0)
            if (tasks.data(t, A.IsWindow) && tasks.data(t, A.IsFullScreen)) { fs = true; break }
        }
        fullScreen = fs
    }

    TaskManager.VirtualDesktopInfo { id: desktops }
    TaskManager.ActivityInfo { id: activities }
    TaskManager.TasksModel {
        id: tasks
        groupMode: TaskManager.TasksModel.GroupDisabled
        activity: activities.currentActivity
        filterByActivity: true
        filterByScreen: false
        filterMinimized: true
        onDataChanged: Qt.callLater(watch.update)
        onCountChanged: Qt.callLater(watch.update)
        Component.onCompleted: {
            if (tasks.hasOwnProperty("filterByCurrentVirtualDesktop")) {
                tasks.filterByCurrentVirtualDesktop = true      // Plasma 6.7+: per-output desktops
            } else {
                tasks.virtualDesktop = Qt.binding(() => desktops.currentDesktop)
                tasks.filterByVirtualDesktop = true
            }
            Qt.callLater(watch.update)
        }
    }
}
