import Toybox.Graphics;
import Toybox.WatchUi;

class FloodStatusView extends WatchUi.View {
    private var _model as FloodDataModel;

    function initialize(model as FloodDataModel) {
        View.initialize();
        _model = model;
    }

    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.MainLayout(dc));
    }

    function onShow() as Void {}

    function onUpdate(dc as Dc) as Void {
        View.onUpdate(dc);

        var w = dc.getWidth();
        var h = dc.getHeight();

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            w * 0.5,
            h * 0.12,
            Graphics.FONT_SMALL,
            "CITY",
            Graphics.TEXT_JUSTIFY_CENTER
        );

        var discharge = _model.currentDischarge.format("%.1f");

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            w * 0.5,
            h * 0.26,
            Graphics.FONT_NUMBER_HOT,
            discharge,
            Graphics.TEXT_JUSTIFY_CENTER
        );

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            w * 0.5,
            h * 0.56,
            Graphics.FONT_SMALL,
            " m³/s",
            Graphics.TEXT_JUSTIFY_CENTER
        );

        dc.setColor(_model.riskColor, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(
            (w * 0.15).toNumber(), //x
            (h * 0.75).toNumber(), //y
            (w * 0.7).toNumber(), //width
            30, //height
            20 //radius
        );

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            w * 0.5,
            h * 0.75,
            Graphics.FONT_SMALL,
            _model.riskLabel,
            Graphics.TEXT_JUSTIFY_CENTER
        );
    }
    function onHide() as Void {}
}
