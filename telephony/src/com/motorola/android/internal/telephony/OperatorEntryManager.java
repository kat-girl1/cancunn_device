package com.motorola.android.internal.telephony;

import com.android.internal.R;
import android.content.Context;
import android.os.Build;
import android.telephony.Rlog;
import android.text.TextUtils;
import android.util.Log;
import java.util.HashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes.dex */
public class OperatorEntryManager {
    private static final boolean DBG = Build.IS_DEBUGGABLE;
    private static Context mContext;
    private static OperatorEntryManager mInstance;
    private boolean isFileLoaded;
    private Map<String, OperatorInfo> mOperatorInfoMap;
    private Map<String, OperatorInfo> mOperatorInfoMapSubsidy;

    class OperatorInfo {
        public String mOperatorName;
        public String[] mOperatorNumerics;

        public OperatorInfo(String str, String str2) {
            this.mOperatorNumerics = null;
            this.mOperatorName = str;
            this.mOperatorNumerics = str2.split(",");
        }

        public String[] getOperatorNumericArray() {
            return this.mOperatorNumerics;
        }
    }

    private OperatorEntryManager(Context context) {
        this.isFileLoaded = false;
        this.mOperatorInfoMap = new HashMap();
        this.mOperatorInfoMapSubsidy = new HashMap();
        mContext = context;
        if (this.isFileLoaded) {
            return;
        }
        this.mOperatorInfoMap.clear();
        this.mOperatorInfoMap = loadCarrierMccMncFileFromXml(R.array.carrier_properties);
        this.mOperatorInfoMapSubsidy.clear();
        this.mOperatorInfoMapSubsidy = loadCarrierMccMncFileFromXml(R.array.cloneable_apps);
        this.isFileLoaded = true;
    }

    public static OperatorEntryManager getInstance(Context context) {
        if (mInstance == null && context != null) {
            mInstance = new OperatorEntryManager(context);
        } else if (context != null) {
            mContext = context;
        }
        return mInstance;
    }

    private Map<String, OperatorInfo> loadCarrierMccMncFileFromXml(int i) {
        HashMap map = new HashMap();
        String[] stringArray = mContext.getResources().getStringArray(i);
        if (stringArray == null || stringArray.length == 0) {
            log("Carrier mcc mnc is empty.");
            return map;
        }
        for (String str : stringArray) {
            String[] strArrSplit = str.split("=");
            if (strArrSplit.length < 2) {
                Log.e("OperatorEntryManager", "Error Parsing Carrier_MccMnc: operatorStr:  has " + strArrSplit.length + " elements.");
            } else {
                log("Carrier MCC MNC File " + strArrSplit[0] + " " + strArrSplit[1]);
                map.put(strArrSplit[0], new OperatorInfo(strArrSplit[0], strArrSplit[1]));
            }
        }
        return map;
    }

    public boolean isHomeSimOperator(String str, String str2) {
        if (TextUtils.isEmpty(str)) {
            log("isHomeSimOperator, no carrier available in MccMnc Xml file. ");
            return false;
        }
        return isOperatorPreferredSimWithRestriction(str, 0, str2);
    }

    public boolean isOperatorPreferredSimWithRestriction(String str, int i, String str2) {
        Map<String, OperatorInfo> map;
        if (TextUtils.isEmpty(str2)) {
            log("isOperatorPreferredSimWithRestriction ro.carrier/channel id is unknown");
            return false;
        }
        log("isOperatorPreferredSimWithRestriction simNumeric is " + str + ", carrier is " + str2 + "restrictionType is " + i);
        if (i == 0) {
            map = this.mOperatorInfoMap;
        } else {
            map = i != 1 ? null : this.mOperatorInfoMapSubsidy;
        }
        if (map == null) {
            log("no operatorInfoMap found.");
            return false;
        }
        OperatorInfo operatorInfo = map.get(str2);
        if (operatorInfo == null) {
            log("isOperatorPreferredSimWithRestriction no preferred operator for " + str2);
            return false;
        }
        for (String str3 : operatorInfo.getOperatorNumericArray()) {
            log("numeric " + str3);
            if (str3.equals(str)) {
                log("simNumeric is " + str + " numeric " + str3);
                return true;
            }
        }
        return false;
    }

    private void log(String str) {
        if (DBG) {
            Rlog.d("OperatorEntryManager", str);
        }
    }
}
