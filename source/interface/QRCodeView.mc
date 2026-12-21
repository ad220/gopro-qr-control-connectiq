import Toybox.Lang;
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Timer;

using Helper.UI as UI;
using Helper.Screen as Screen;

class QRCodeView extends WatchUi.View {

    var data as LabsData;
    var qr as QRCode;

    function initialize(data as LabsData) {
        View.initialize();

        self.data = data;
        self.qr = new QRCode(data.command, null, data.matrix);
    }

    function onShow() as Void {
        if (qr.isReady()) { return; }

        System.println("loading");
        var view = new UI.LoadingView(null, Rez.Drawables.LoadingQR, qr, method(:onReady));
        pushView(view, new UI.LoadingDlgt(), SLIDE_LEFT);
    }

    function onReady(qr as QRCode) as Void {
        popView(SLIDE_LEFT);
    }

    // Update the view
    function onUpdate(dc as Dc) as Void {
        // Call the parent onUpdate function to redraw the layout
        View.onUpdate(dc);

        if (!qr.isReady()) { return; }

        var matrix = qr.getMatrix();
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_WHITE);
        dc.clear();

        var size = matrix.size();
        var pixelSize = (Screen.WIDTH / Math.sqrt(2) / size - 0.1).toNumber();
        var startPos = (Screen.WIDTH - (size * pixelSize)) / 2;
        var x;
        var y = startPos;
        for (var i=0; i<size; i++) {
            x = startPos;
            for (var j=0; j<size; j++) {
                if (matrix[i][j] != 0) {
                    dc.fillRectangle(x, y, pixelSize, pixelSize);
                }
                x += pixelSize;
            }
            y += pixelSize;
        }
    }
}


class QRCodeDelegate extends WatchUi.BehaviorDelegate {

    private var view as QRCodeView;

    public function initialize(view as QRCodeView) {
        BehaviorDelegate.initialize();

        self.view = view;
    }

    public function onSelect() as Boolean {
        if (view.qr.isReady()) {
            view.data.matrix = view.qr.getMatrix();
            switchToView(new Rez.Menus.QROptions(), new QROptionsDelegate(view.data), SLIDE_LEFT);
        }
        return true;
    }
    
    public function onBack() as Boolean {
        if (Application.Storage.getValue("paramsOf:"+view.data.command) == null) {
            onSelect();
        } else {
            getApp().returnHome();
        }
        return true;
    }

    public function onMenu() as Boolean {
        return onSelect();
    }
}
