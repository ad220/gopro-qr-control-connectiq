import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.Application;


class MainMenuDelegate extends WatchUi.Menu2InputDelegate {

    public function initialize(menu as Menu2) {
        Menu2InputDelegate.initialize();

        var qrcodes = Application.Storage.getValue("qrcodes") as Array<String>?;
        if (qrcodes == null) {
            qrcodes = [] as Array<String>;
            Application.Storage.setValue("qrcodes", qrcodes as ValueType);
        }

        var newIcon = new Bitmap({
            :rezId => Rez.Drawables.New,
            :locX => LAYOUT_HALIGN_CENTER,
            :locY => LAYOUT_VALIGN_CENTER
        });
        menu.addItem(new IconMenuItem(Rez.Strings.NewQR, null, "new", newIcon, null));

        var qrIcon = new Bitmap({
            :rezId => Rez.Drawables.QR,
            :locX => LAYOUT_HALIGN_CENTER,
            :locY => LAYOUT_VALIGN_CENTER
        });
        for (var i=0; i<qrcodes.size(); i++) {
            var label = qrcodes[i].substring(0, qrcodes[i].length()) as String;
            if (label.length()>8) {
                label = label.substring(0, 8) + "...";
            }
            menu.addItem(new IconMenuItem(label, null, qrcodes[i], qrIcon, null));
        }

        var settingsIcon = new Bitmap({
            :rezId => Rez.Drawables.Settings,
            :locX => LAYOUT_HALIGN_CENTER,
            :locY => LAYOUT_VALIGN_CENTER
        });
        menu.addItem(new IconMenuItem(Rez.Strings.Settings, null, "settings", settingsIcon, null));
    }

    public function onSelect(item as MenuItem) as Void {
        var id = item.getId() as String;
        if (id.equals("new")) {
            var data = new LabsData(null);
            var menu = new Rez.Menus.LabsMenu();
            switchToView(menu, new LabsMenuDelegate(menu, data), SLIDE_LEFT);
        } else if (id.equals("settings")) {
            var menu = new Rez.Menus.AppSettings();
            switchToView(menu, new AppSettings(menu), SLIDE_LEFT);
        } else {
            var data = new LabsData(id);
            var view = new QRCodeView(data);
            switchToView(view, new QRCodeDelegate(view), SLIDE_LEFT);
        }
    }
}