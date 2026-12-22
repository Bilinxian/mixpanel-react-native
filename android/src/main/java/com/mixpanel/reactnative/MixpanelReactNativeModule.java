package com.mixpanel.reactnative;

import com.mixpanel.android.mpmetrics.MixpanelAPI;

import com.facebook.react.bridge.Promise;
import com.facebook.react.bridge.ReactApplicationContext;
import com.facebook.react.bridge.ReactMethod;
import com.facebook.react.bridge.ReadableArray;
import com.facebook.react.bridge.ReadableMap;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.util.Map;
import java.util.Arrays;

import javax.annotation.Nullable;

public class MixpanelReactNativeModule extends NativeMixpanelReactNativeSpec {

    private final ReactApplicationContext mReactContext;

    public MixpanelReactNativeModule(ReactApplicationContext reactContext) {
        super(reactContext);
        this.mReactContext = reactContext;
    }

    // Spec 中任意类型参数以单元素数组传入，取第 0 个还原
    private static Object unbox(ReadableArray box) {
        return ReactNativeHelper.dynamicToObject(box.getDynamic(0));
    }

    @Override
    public void initialize(String token, boolean trackAutomaticEvents, boolean optOutTrackingDefault, ReadableMap metadata, String serverURL, @Nullable Boolean useGzipCompression) {
        try {
            JSONObject mixpanelProperties = ReactNativeHelper.reactToJSON(metadata);
            AutomaticProperties.setAutomaticProperties(mixpanelProperties);
            MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, optOutTrackingDefault, mixpanelProperties, null, trackAutomaticEvents);
            instance.setServerURL(serverURL);
            if (Boolean.TRUE.equals(useGzipCompression)) {
                instance.setShouldGzipRequestPayload(true);
            }
        } catch (JSONException e) {
        }
    }

    @Override
    public void setServerURL(final String token, final String serverURL) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            return;
        }
        synchronized (instance) {
            instance.setServerURL(serverURL);
        }
    }

    @Override
    public void setUseIpAddressForGeolocation(final String token, boolean useIpAddressForGeolocation) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            return;
        }
        synchronized (instance) {
            instance.setUseIpAddressForGeolocation(useIpAddressForGeolocation);
        }
    }

    @Override
    public void setFlushBatchSize(final String token, double flushBatchSize) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            return;
        }
        synchronized (instance) {
            instance.setFlushBatchSize((int) flushBatchSize);
        }
    }

    @Override
    public void setLoggingEnabled(final String token, boolean enableLogging) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            return;
        }
        synchronized (instance) {
            instance.setEnableLogging(enableLogging);
        }
    }

    @Override
    public void hasOptedOutTracking(final String token, Promise promise) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            promise.reject("Instance Error", "Failed to get Mixpanel instance");
            return;
        }
        synchronized (instance) {
            promise.resolve(instance.hasOptedOutTracking());
        }
    }

    @Override
    public void optInTracking(final String token) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            return;
        }
        synchronized (instance) {
            instance.optInTracking();
        }
    }

    @Override
    public void optOutTracking(final String token) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            return;
        }
        synchronized (instance) {
            instance.optOutTracking();
        }
    }

    @Override
    public void identify(final String token, final String distinctId) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            return;
        }
        synchronized (instance) {
            instance.identify(distinctId);
        }
    }

    @Override
    public void getDistinctId(final String token, Promise promise) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            promise.reject("Instance Error", "Failed to get Mixpanel instance");
            return;
        }
        synchronized (instance) {
            promise.resolve(instance.getDistinctId());
        }
    }

    @Override
    public void getDeviceId(final String token, Promise promise) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            promise.reject("Instance Error", "Failed to get Mixpanel instance");
            return;
        }
        synchronized (instance) {
            promise.resolve(instance.getAnonymousId());
        }
    }

    @Override
    public void track(final String token, final String eventName, ReadableMap properties) {
        try {
            MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
            if (instance == null) {
                return;
            }
            synchronized (instance) {
                JSONObject eventProperties = ReactNativeHelper.reactToJSON(properties);
                AutomaticProperties.appendLibraryProperties(eventProperties);
                instance.track(eventName, eventProperties);
            }
        } catch (JSONException e) {
        }
    }

    @Override
    public void registerSuperProperties(final String token, ReadableMap properties) {
        try {
            MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
            if (instance == null) {
                return;
            }
            synchronized (instance) {
                JSONObject superProperties = ReactNativeHelper.reactToJSON(properties);
                instance.registerSuperProperties(superProperties);
            }
        } catch (JSONException e) {

        }
    }

    @Override
    public void registerSuperPropertiesOnce(final String token, ReadableMap properties) {
        try {
            MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
            if (instance == null) {
                return;
            }
            synchronized (instance) {
                JSONObject superProperties = ReactNativeHelper.reactToJSON(properties);
                instance.registerSuperPropertiesOnce(superProperties);

            }
        } catch (JSONException e) {

        }
    }

    @Override
    public void unregisterSuperProperty(final String token, String superPropertyName) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            return;
        }
        synchronized (instance) {
            instance.unregisterSuperProperty(superPropertyName);
        }
    }

    @Override
    public void unionValues(final String token, String name, ReadableArray value) {
        try {
            MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
            if (instance == null) {

                return;
            }
            synchronized (instance) {
                JSONArray propertyValue = ReactNativeHelper.reactToJSON(value);
                instance.getPeople().union(name, propertyValue);

            }
        } catch (JSONException e) {

        }
    }

    @Override
    public void getSuperProperties(final String token, Promise promise) {
        try {
            MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
            if (instance == null) {
                promise.reject("Instance Error", "Failed to get Mixpanel instance");
                return;
            }
            synchronized (instance) {
                promise.resolve(ReactNativeHelper.convertJsonToMap(instance.getSuperProperties()));
            }
        } catch (JSONException e) {
            promise.reject("JSON Error", e);
        }
    }

    @Override
    public void clearSuperProperties(final String token) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            return;
        }
        synchronized (instance) {
            instance.clearSuperProperties();
        }
    }

    @Override
    public void alias(final String token, String alias, String original) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            return;
        }
        synchronized (instance) {
            instance.alias(alias, original);
        }
    }

    @Override
    public void reset(final String token) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            return;
        }
        synchronized (instance) {
            instance.reset();
        }
    }

    @Override
    public void flush(final String token) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            return;
        }
        synchronized (instance) {
            instance.flush();
        }
    }

    @Override
    public void timeEvent(final String token, final String eventName) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            return;
        }
        synchronized (instance) {
            instance.timeEvent(eventName);
        }
    }

    @Override
    public void eventElapsedTime(final String token, final String eventName, Promise promise) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            promise.reject("Instance Error", "Failed to get Mixpanel instance");
            return;
        }
        synchronized (instance) {
            promise.resolve(instance.eventElapsedTime(eventName));
        }
    }

    @Override
    public void setPeopleProperties(final String token, ReadableMap properties) {
        try {
            MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
            if (instance == null) {
                return;
            }
            synchronized (instance) {
                JSONObject sendProperties = ReactNativeHelper.reactToJSON(properties);
                AutomaticProperties.appendLibraryProperties(sendProperties);
                instance.getPeople().set(sendProperties);
            }
        } catch (JSONException e) {
        }
    }

    @Override
    public void unset(final String token, String propertyName) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            return;
        }
        synchronized (instance) {
            instance.getPeople().unset(propertyName);
        }
    }

    @Override
    public void setOnce(final String token, ReadableMap properties) {
        try {
            MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
            if (instance == null) {
                return;
            }
            synchronized (instance) {
                JSONObject sendProperties = ReactNativeHelper.reactToJSON(properties);
                AutomaticProperties.appendLibraryProperties(sendProperties);
                instance.getPeople().setOnce(sendProperties);
            }
        } catch (JSONException e) {
        }
    }

    @Override
    public void trackCharge(final String token, double charge, ReadableMap properties) {
        try {
            MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
            if (instance == null) {
                return;
            }
            synchronized (instance) {
                JSONObject transactionValue = ReactNativeHelper.reactToJSON(properties);
                instance.getPeople().trackCharge(charge, transactionValue);
            }
        } catch (JSONException e) {
        }
    }

    @Override
    public void clearCharges(final String token) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            return;
        }
        synchronized (instance) {
            instance.getPeople().clearCharges();
        }
    }

    @Override
    public void increment(final String token, ReadableMap properties) {
        Map incrementProperties = ReactNativeHelper.toMap(properties);
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            return;
        }
        synchronized (instance) {
            instance.getPeople().increment(incrementProperties);
        }
    }

    @Override
    public void append(final String token, String name, ReadableArray valueBox) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            return;
        }
        synchronized (instance) {
            instance.getPeople().append(name, unbox(valueBox));
        }
    }

    @Override
    public void deleteUser(final String token) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            return;
        }
        synchronized (instance) {
            instance.getPeople().deleteUser();
        }
    }

    @Override
    public void remove(final String token, String name, ReadableArray valueBox) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            return;
        }
        synchronized (instance) {
            instance.getPeople().remove(name, unbox(valueBox));
        }
    }

    @Override
    public void trackWithGroups(final String token, String eventName, ReadableMap properties, ReadableMap groups) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            return;
        }
        synchronized (instance) {
            Map eventProperties = ReactNativeHelper.toMap(properties);
            Map eventGroups = ReactNativeHelper.toMap(groups);
            instance.trackWithGroups(eventName, eventProperties, eventGroups);
        }
    }


    @Override
    public void setGroup(final String token, String groupKey, ReadableArray groupIDBox) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {

            return;
        }
        synchronized (instance) {
            instance.setGroup(groupKey, unbox(groupIDBox));

        }
    }

    @ReactMethod
    public void setGroups(final String token, String groupKey, ReadableArray groupIDs, Promise promise) throws JSONException {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            promise.reject("Instance Error", "Failed to get Mixpanel instance");
            return;
        }
        synchronized (instance) {
            instance.setGroup(groupKey, Arrays.asList(ReactNativeHelper.toArray(groupIDs)));
            promise.resolve(null);
        }
    }

    @Override
    public void addGroup(final String token, String groupKey, ReadableArray groupIDBox) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            return;
        }
        synchronized (instance) {
            instance.addGroup(groupKey, unbox(groupIDBox));
        }
    }

    @Override
    public void removeGroup(final String token, String groupKey, ReadableArray groupIDBox) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            return;
        }
        synchronized (instance) {
            instance.removeGroup(groupKey, unbox(groupIDBox));
        }
    }

    @Override
    public void deleteGroup(final String token, String groupKey, ReadableArray groupIDBox) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {
            return;
        }
        synchronized (instance) {
            instance.getGroup(groupKey, unbox(groupIDBox)).deleteGroup();
        }
    }

    @Override
    public void groupSetProperties(final String token, String groupKey, ReadableArray groupIDBox, ReadableMap properties) {
        try {
            MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
            if (instance == null) {
                return;
            }
            synchronized (instance) {
                JSONObject sendProperties = ReactNativeHelper.reactToJSON(properties);
                instance.getGroup(groupKey, unbox(groupIDBox)).set(sendProperties);
            }
        } catch (JSONException e) {

        }
    }

    @Override
    public void groupSetPropertyOnce(final String token, String groupKey, ReadableArray groupIDBox, ReadableMap properties) {
        try {
            MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
            if (instance == null) {
                return;
            }
            synchronized (instance) {
                JSONObject sendProperties = ReactNativeHelper.reactToJSON(properties);
                instance.getGroup(groupKey, unbox(groupIDBox)).setOnce(sendProperties);
            }
        } catch (JSONException e) {

        }
    }

    @Override
    public void groupUnsetProperty(final String token, String groupKey, ReadableArray groupIDBox, String propertyName) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {

            return;
        }
        synchronized (instance) {
            instance.getGroup(groupKey, unbox(groupIDBox)).unset(propertyName);
        }
    }

    @Override
    public void groupRemovePropertyValue(final String token, String groupKey, ReadableArray groupIDBox, String name, ReadableArray valueBox) {
        MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
        if (instance == null) {

            return;
        }
        synchronized (instance) {
            instance.getGroup(groupKey, unbox(groupIDBox)).remove(name, unbox(valueBox));

        }
    }

    @Override
    public void groupUnionProperty(final String token, String groupKey, ReadableArray groupIDBox, String name, ReadableArray values) {
        try {
            MixpanelAPI instance = MixpanelAPI.getInstance(this.mReactContext, token, true);
            if (instance == null) {
                return;
            }
            synchronized (instance) {
                JSONArray arrayValues = ReactNativeHelper.reactToJSON(values);
                instance.getGroup(groupKey, unbox(groupIDBox)).union(name, arrayValues);

            }
        } catch (JSONException e) {

        }
    }

    // iOS only，Android 端 JS 层已拦截，这里仅兜底
    @Override
    public void setFlushOnBackground(final String token, boolean flushOnBackground) {

    }
}
