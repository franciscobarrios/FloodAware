import Toybox.Application;
import Toybox.Background;
import Toybox.Communications;
import Toybox.Lang;
import Toybox.System;

(:background)
class FloodBackgroundService extends System.ServiceDelegate {

    // Storage keys (matching FloodDataModel)
    const KEY_LATITUDE   = "cached_lat";
    const KEY_LONGITUDE  = "cached_lon";
    const DEFAULT_LAT    = 13.7563;
    const DEFAULT_LON    = 100.5018;

    function initialize() {
        ServiceDelegate.initialize();
    }

    function onTemporalEvent() as Void {
        var lat = Application.Storage.getValue(KEY_LATITUDE);
        var lon = Application.Storage.getValue(KEY_LONGITUDE);

        var latStr = (lat instanceof Float || lat instanceof Double)
            ? lat.format("%.4f")
            : DEFAULT_LAT.format("%.4f");
        var lonStr = (lon instanceof Float || lon instanceof Double)
            ? lon.format("%.4f")
            : DEFAULT_LON.format("%.4f");

        var url = "https://flood-api.open-meteo.com/v1/flood";
        var params = {
            "latitude"      => latStr,
            "longitude"     => lonStr,
            "daily"         => "river_discharge,river_discharge_median,river_discharge_max",
            "timezone"      => "auto",
            "past_days"     => "3",
            "forecast_days" => "7"
        };

        var options = {
            :method       => Communications.HTTP_REQUEST_METHOD_GET,
            :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
        };

        Communications.makeWebRequest(url, params, options, method(:onReceiveWebRequest));
    }

    function onReceiveWebRequest(responseCode as Number, data as Dictionary or String or Null) as Void {
        if (responseCode == 200 && data instanceof Dictionary) {
            Background.exit(data);
        } else {
            Background.exit(null);
        }
    }
}