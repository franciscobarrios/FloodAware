import Toybox.Application;
import Toybox.Background;
import Toybox.Communications;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

(:background)
class FloodAwareApp extends Application.AppBase {

    private var _model as FloodDataModel;

    // Default coordinates (Bangkok) if GPS has never locked
    const DEFAULT_LAT = 13.83;
    const DEFAULT_LON = 100.58;

    // Storage keys (matching FloodDataModel)
    const KEY_LATITUDE = "cached_lat";
    const KEY_LONGITUDE = "cached_lon";

    function initialize() {
        AppBase.initialize();
        _model = new FloodDataModel();
    }

    function onStart(state as Dictionary?) as Void {
        // Register periodic background sync every 30 minutes
        if (Toybox.System has :ServiceDelegate) {
            var lastEvent = Background.getLastTemporalEventTime();
            if (lastEvent == null) {
                Background.registerForTemporalEvent(new Time.Duration(30 * 60));
            }
        }

        // Fetch initial flood data on launch
        fetchFloodData();
    }

    function onStop(state as Dictionary?) as Void {
    }

    // Fetch flood data from the Open-Meteo API
    function fetchFloodData() as Void {
        var lat = Application.Storage.getValue(KEY_LATITUDE);
        var lon = Application.Storage.getValue(KEY_LONGITUDE);

        if (lat == null || lon == null) {
            lat = DEFAULT_LAT;
            lon = DEFAULT_LON;
            Application.Storage.setValue(KEY_LATITUDE, lat);
            Application.Storage.setValue(KEY_LONGITUDE, lon);
        }

        var latStr = lat.format("%.4f");
        var lonStr = lon.format("%.4f");

        var url = "https://flood-api.open-meteo.com/v1/flood";
        var params = {
            "latitude"      => latStr,
            "longitude"     => lonStr,
            "daily"         => "river_discharge,river_discharge_max,river_discharge_mean,river_discharge_median",
            "timezone"      => "Asia/Bangkok",
            "past_days"     => "3",
            "forecast_days" => "7"
        };

        var options = {
            :method       => Communications.HTTP_REQUEST_METHOD_GET,
            :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
        };

        if (DEBUG) {
            System.println("=== Flood API Request ===");
            System.println("URL: " + url);
            System.println("Params: latitude=" + latStr + ", longitude=" + lonStr + ", daily=" + params["daily"] + ", timezone=" + params["timezone"] + ", past_days=" + params["past_days"] + ", forecast_days=" + params["forecast_days"]);
            System.println("=========================");
        }
        Communications.makeWebRequest(
            url,
            params,
            options,
            method(:onReceiveResponse)
        );
    }

    function onReceiveResponse(
        responseCode as Number,
        data as Dictionary or String or Null
    ) as Void {
        if (responseCode == 200 && data instanceof Dictionary) {
            if (DEBUG) {
                System.println("=== Flood API Response ===");
                System.println("Status: 200 OK");
                System.println("Data: " + data.toString());
                System.println("==========================");
            }
            _model.saveAndParseData(data);
            WatchUi.requestUpdate();
        } else {
            if (DEBUG) {
                System.println("HTTP Error Code: " + responseCode);
            }
        }
    }

    // Triggered when Background.exit(data) completes
    function onBackgroundData(data as Application.PersistableType) as Void {
        if (data instanceof Dictionary) {
            _model.saveAndParseData(data);
            WatchUi.requestUpdate();
        }
    }

    function getServiceDelegate() as [System.ServiceDelegate] {
        return [ new FloodBackgroundService() ];
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        var view = new FloodStatusView(_model);
        return [ view, new FloodStatusDelegate(_model) ];
    }
}