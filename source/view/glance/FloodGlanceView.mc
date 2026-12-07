import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

(:glance)
class FloodGlanceView extends WatchUi.GlanceView {

    private var _model as FloodDataModel;

    function initialize(model as FloodDataModel) {
        GlanceView.initialize();
        _model = model;
    }

    function onShow() as Void {
        _model.loadFromStorage();
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var w = dc.getWidth();
        var h = dc.getHeight();

        // Top row: Title
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(4, h * 0.15, Graphics.FONT_GLANCE, "FLOODAWARE", Graphics.TEXT_JUSTIFY_LEFT);

        // Bottom row: Status pill + discharge value
        if (_model.hasData) {
            dc.setColor(_model.riskColor, Graphics.COLOR_TRANSPARENT);
            dc.drawText(4, h * 0.52, Graphics.FONT_GLANCE_NUMBER, _model.riskLabel, Graphics.TEXT_JUSTIFY_LEFT);

            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
            var valText = _model.currentDischarge.format("%.1f") + " m3/s";
            dc.drawText(w - 4, h * 0.55, Graphics.FONT_GLANCE, valText, Graphics.TEXT_JUSTIFY_RIGHT);
        } else {
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.drawText(4, h * 0.55, Graphics.FONT_GLANCE, "Open to sync...", Graphics.TEXT_JUSTIFY_LEFT);
        }
    }
}