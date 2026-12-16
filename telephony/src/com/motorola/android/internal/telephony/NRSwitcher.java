package com.motorola.android.internal.telephony;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.sysprop.TelephonyProperties;
import android.os.Build;
import android.os.Handler;
import android.os.HandlerThread;
import android.os.Looper;
import android.os.Message;
import android.os.PersistableBundle;
import android.telephony.CarrierConfigManager;
import android.telephony.RadioAccessFamily;
import android.telephony.Rlog;
import android.telephony.SubscriptionInfo;
import android.telephony.SubscriptionManager;
import android.telephony.TelephonyManager;
import com.android.internal.telephony.InboundSmsTracker;
import com.android.internal.telephony.PhoneFactory;
import com.android.internal.telephony.subscription.SubscriptionManagerService;
import com.android.internal.util.ArrayUtils;
import com.motorola.android.internal.telephony.msim.PreferredNetworkSwitcher;
import java.util.Iterator;
import java.util.List;
import java.util.Optional;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.function.Function;
import java.util.function.Predicate;

/* JADX INFO: loaded from: classes.dex */
public class NRSwitcher {
    private static NRSwitcher sInstance = null;
    private static int sNumberOfSlotsSupportNR = -1;
    private Context mContext;
    private NRSwitcherHandlerThread mHandlerThread;
    private AtomicBoolean mWorkingInProgress;
    private BroadcastReceiver mReceiver = null;
    private NRSwitcherHandler mHandler = null;

    private static void logv(String str) {
    }

    private NRSwitcher(Context context) {
        this.mContext = null;
        this.mHandlerThread = null;
        AtomicBoolean atomicBoolean = new AtomicBoolean();
        this.mWorkingInProgress = atomicBoolean;
        this.mContext = context;
        atomicBoolean.set(false);
        NRSwitcherHandlerThread nRSwitcherHandlerThread = new NRSwitcherHandlerThread("NRSwitcher");
        this.mHandlerThread = nRSwitcherHandlerThread;
        nRSwitcherHandlerThread.start();
    }

    private static synchronized NRSwitcher getInstance(Context context) {
        try {
            if (sInstance == null) {
                sInstance = new NRSwitcher(context);
            }
        } catch (Throwable th) {
            throw th;
        }
        return sInstance;
    }

    public static final void startUp(Context context) {
        if (numberOfSlotsSupportNR() < 1) {
            logd("Not a NR device.");
        } else {
            logv("startUp");
            getInstance(context);
        }
    }

    public static final void factoryReset(int i) {
        ExtTelephonyUtils extTelephonyUtils = PhoneFactory.getExtTelephonyUtils();
        if (extTelephonyUtils == null) {
            loge("factoryReset : ExtTelephonyUtils not ready.");
            return;
        }
        extTelephonyUtils.factoryResetNRAdjustment(i);
        NRSwitcher nRSwitcher = sInstance;
        if (nRSwitcher != null) {
            nRSwitcher.mHandler.sendEmptyMessageDelayed(1, 5000L);
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void registerReceiver() {
        if (this.mReceiver != null) {
            return;
        }
        logv("registerReceiver");
        this.mReceiver = new BroadcastReceiver() { // from class: com.motorola.android.internal.telephony.NRSwitcher.1
            @Override // android.content.BroadcastReceiver
            public void onReceive(Context context, Intent intent) {
                if (!intent.getAction().equals("android.telephony.action.CARRIER_CONFIG_CHANGED") || NRSwitcher.this.mHandler == null) {
                    return;
                }
                NRSwitcher.this.mHandler.sendEmptyMessage(1);
            }
        };
        this.mContext.registerReceiver(this.mReceiver, new IntentFilter("android.telephony.action.CARRIER_CONFIG_CHANGED"), null, this.mHandler);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onCarrierConfigChanged() {
        logd("onCarrierConfigChanged");
        if (!isCarrierConfigReadyForAllSubs()) {
            logd("isCarrierConfigReadyForAllSubs:false");
        } else {
            workOnIncorrectNetworkMode();
            workOnNRStatus();
        }
    }

    private boolean isCarrierConfigReadyForAllSubs() {
        List<SubscriptionInfo> activeSubscriptions = getActiveSubscriptions();
        CarrierConfigManager carrierConfigManager = (CarrierConfigManager) this.mContext.getSystemService(CarrierConfigManager.class);
        if (carrierConfigManager == null) {
            logv("isCarrierConfigReadyForAllSubs : ccManager == null");
            return false;
        }
        if (activeSubscriptions == null || activeSubscriptions.size() == 0) {
            logv("isCarrierConfigReadyForAllSubs : activeSubs is empty");
            return false;
        }
        if (PhoneFactory.getExtTelephonyUtils() == null) {
            loge("ExtTelephonyUtils not ready.");
            return false;
        }
        for (SubscriptionInfo subscriptionInfo : activeSubscriptions) {
            if (!CarrierConfigManager.isConfigForIdentifiedCarrier(carrierConfigManager.getConfigForSubId(subscriptionInfo.getSubscriptionId()))) {
                logv("isCarrierConfigReadyForAllSubs : CarrierConfig not ready for " + subscriptionInfo.getSubscriptionId());
                return false;
            }
        }
        logv("isCarrierConfigReadyForAllSubs : true");
        return true;
    }

    private List<SubscriptionInfo> getActiveSubscriptions() {
        SubscriptionManager subscriptionManager = (SubscriptionManager) this.mContext.getSystemService(SubscriptionManager.class);
        if (subscriptionManager == null) {
            return null;
        }
        return subscriptionManager.getActiveSubscriptionInfoList();
    }

    private static int numberOfSlotsSupportNR() {
        int i = sNumberOfSlotsSupportNR;
        if (i >= 0) {
            return i;
        }
        sNumberOfSlotsSupportNR = 0;
        if (isNRIncludedInNetworkMode(((Integer) Optional.of(TelephonyProperties.default_network()).filter(new Predicate() { // from class: com.motorola.android.internal.telephony.NRSwitcher$$ExternalSyntheticLambda0
            @Override // java.util.function.Predicate
            public final boolean test(Object obj) {
                return NRSwitcher.lambda$numberOfSlotsSupportNR$0((List) obj);
            }
        }).map(new Function() { // from class: com.motorola.android.internal.telephony.NRSwitcher$$ExternalSyntheticLambda1
            @Override // java.util.function.Function
            public final Object apply(Object obj) {
                return NRSwitcher.lambda$numberOfSlotsSupportNR$1((List) obj);
            }
        }).orElse(-1)).intValue())) {
            sNumberOfSlotsSupportNR++;
        }
        if (isNRIncludedInNetworkMode(((Integer) Optional.of(TelephonyProperties.default_network()).filter(new Predicate() { // from class: com.motorola.android.internal.telephony.NRSwitcher$$ExternalSyntheticLambda2
            @Override // java.util.function.Predicate
            public final boolean test(Object obj) {
                return NRSwitcher.lambda$numberOfSlotsSupportNR$2((List) obj);
            }
        }).map(new Function() { // from class: com.motorola.android.internal.telephony.NRSwitcher$$ExternalSyntheticLambda3
            @Override // java.util.function.Function
            public final Object apply(Object obj) {
                return NRSwitcher.lambda$numberOfSlotsSupportNR$3((List) obj);
            }
        }).orElse(-1)).intValue())) {
            sNumberOfSlotsSupportNR++;
        }
        return sNumberOfSlotsSupportNR;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static /* synthetic */ boolean lambda$numberOfSlotsSupportNR$0(List list) {
        return !list.isEmpty();
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static /* synthetic */ Integer lambda$numberOfSlotsSupportNR$1(List list) {
        return (Integer) list.get(0);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static /* synthetic */ boolean lambda$numberOfSlotsSupportNR$2(List list) {
        return list.size() > 1;
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static /* synthetic */ Integer lambda$numberOfSlotsSupportNR$3(List list) {
        return (Integer) list.get(1);
    }

    private void workOnIncorrectNetworkMode() {
        logv("workOnIncorrectNetworkMode");
        if (TelephonyManager.from(this.mContext).getActiveModemCount() < 2) {
            logv("workOnIncorrectNetworkMode : Single SIM device.");
            return;
        }
        List<SubscriptionInfo> activeSubscriptions = getActiveSubscriptions();
        if (activeSubscriptions == null || activeSubscriptions.size() < 2) {
            logv("workOnIncorrectNetworkMode : No active sub.");
            return;
        }
        if (numberOfSlotsSupportNR() > 1) {
            logv("workOnIncorrectNetworkMode : Both slots support NR.");
        } else if (moreThanOneSlotConfiguredNR(activeSubscriptions) && isDDSInDevice(activeSubscriptions)) {
            startCorrectingNetworkMode(0L);
        }
    }

    private void startCorrectingNetworkMode(long j) {
        if (this.mHandler == null) {
            return;
        }
        logv("startCorrectingNetworkMode : delay = " + j);
        this.mHandler.sendEmptyMessageDelayed(2, j);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onStartCorrectingNetworkMode() {
        if (this.mWorkingInProgress.get()) {
            logv("onStartCorrectingNetworkMode : another job running.");
            startCorrectingNetworkMode(1000L);
            return;
        }
        this.mWorkingInProgress.set(true);
        PreferredNetworkSwitcher preferredNetworkSwitcher = PhoneFactory.getPreferredNetworkSwitcher();
        if (preferredNetworkSwitcher == null) {
            this.mWorkingInProgress.set(false);
            loge("PreferredNetworkSwitcher not found!");
            return;
        }
        int defaultDataSubscriptionId = SubscriptionManager.getDefaultDataSubscriptionId();
        logv("onStartCorrectingNetworkMode : dds = " + defaultDataSubscriptionId);
        int defaultDataSubIdWithNwAutoSwitch = preferredNetworkSwitcher.setDefaultDataSubIdWithNwAutoSwitch(defaultDataSubscriptionId);
        if (defaultDataSubIdWithNwAutoSwitch == -6 || defaultDataSubIdWithNwAutoSwitch == 0) {
            logv("onStartCorrectingNetworkMode : setDefaultDataSubIdWithNwAutoSwitch started.");
            checkPreferredNetworkSwitcherProgress(5000L);
        } else {
            this.mWorkingInProgress.set(false);
        }
    }

    private void checkPreferredNetworkSwitcherProgress(long j) {
        NRSwitcherHandler nRSwitcherHandler = this.mHandler;
        if (nRSwitcherHandler == null) {
            return;
        }
        nRSwitcherHandler.sendEmptyMessageDelayed(3, j);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onCheckPreferredNetworkSwitcherProgress() {
        if (PhoneFactory.getPreferredNetworkSwitcher().isWorkingInProcess()) {
            logv("onCheckPreferredNetworkSwitcherProgress : still working...");
            checkPreferredNetworkSwitcherProgress(1000L);
        } else {
            logv("onCheckPreferredNetworkSwitcherProgress : job finished.");
            this.mWorkingInProgress.set(false);
        }
    }

    private static boolean isNRIncludedInNetworkMode(int i) {
        logv("isNRIncludedInNetworkMode : " + i);
        return i >= 0 && (RadioAccessFamily.getRafFromNetworkType(i) & InboundSmsTracker.DEST_PORT_FLAG_3GPP2_WAP_PDU) == 524288;
    }

    private boolean moreThanOneSlotConfiguredNR(List<SubscriptionInfo> list) {
        if (list != null && list.size() >= 2) {
            int simSlotIndex = -1;
            for (SubscriptionInfo subscriptionInfo : list) {
                if (isNRIncludedInNetworkMode(RadioAccessFamily.getNetworkTypeFromRaf((int) PhoneFactory.getPhone(SubscriptionManagerService.getInstance().getPhoneId(subscriptionInfo.getSubscriptionId())).getAllowedNetworkTypes(0)))) {
                    if (simSlotIndex == -1) {
                        simSlotIndex = subscriptionInfo.getSimSlotIndex();
                    } else {
                        logv("moreThanOneSlotConfiguredNR : aNREnabledSlot = " + simSlotIndex + " and " + subscriptionInfo.getSimSlotIndex());
                        return true;
                    }
                }
            }
            logv("isNRIncludedInNetworkMode : false.");
        }
        return false;
    }

    private boolean isDDSInDevice(List<SubscriptionInfo> list) {
        if (list == null || list.isEmpty()) {
            return false;
        }
        int defaultDataSubscriptionId = SubscriptionManager.getDefaultDataSubscriptionId();
        Iterator<SubscriptionInfo> it = list.iterator();
        while (it.hasNext()) {
            if (it.next().getSubscriptionId() == defaultDataSubscriptionId) {
                logv("isDDSInDevice : Yes, sub" + defaultDataSubscriptionId);
                return true;
            }
        }
        return false;
    }

    private void workOnNRStatus() {
        if (!isCarrierConfigReadyForAllSubs()) {
            logd("workOnNRStatus : Not all CarrierConfig ready.");
        } else {
            logv("workOnNRStatus");
            startAdjustNetworkModeForNR(0L);
        }
    }

    private void startAdjustNetworkModeForNR(long j) {
        if (this.mHandler == null) {
            return;
        }
        logv("startAdjustNetworkModeForNR : delay=" + j);
        this.mHandler.sendEmptyMessageDelayed(4, j);
    }

    /* JADX INFO: Access modifiers changed from: private */
    public void onStartAdjustNetworkModeForNR() {
        if (this.mWorkingInProgress.get()) {
            logv("onStartAdjustNetworkModeForNR : Another job running.");
            startAdjustNetworkModeForNR(1000L);
            return;
        }
        PreferredNetworkSwitcher preferredNetworkSwitcher = PhoneFactory.getPreferredNetworkSwitcher();
        if (preferredNetworkSwitcher != null && preferredNetworkSwitcher.isWorkingInProcess()) {
            logv("onStartAdjustNetworkModeForNR : PreferredNetworkSwitcher job running.");
            startAdjustNetworkModeForNR(5000L);
            return;
        }
        ExtTelephonyUtils extTelephonyUtils = PhoneFactory.getExtTelephonyUtils();
        if (extTelephonyUtils == null) {
            loge("onStartAdjustNetworkModeForNR : ExtTelephonyUtils not ready.");
            return;
        }
        this.mWorkingInProgress.set(true);
        List<SubscriptionInfo> activeSubscriptions = getActiveSubscriptions();
        int defaultDataSubscriptionId = SubscriptionManager.getDefaultDataSubscriptionId();
        for (SubscriptionInfo subscriptionInfo : activeSubscriptions) {
            int subscriptionId = subscriptionInfo.getSubscriptionId();
            logv("onStartAdjustNetworkModeForNR : sub" + subscriptionId);
            boolean zWasNREnabledAtLastAdjustment = extTelephonyUtils.wasNREnabledAtLastAdjustment(subscriptionId);
            logv("onStartAdjustNetworkModeForNR : lastTimeNREnabled=" + zWasNREnabledAtLastAdjustment);
            boolean zIsNREnabledForCarrier = isNREnabledForCarrier(subscriptionId);
            logv("onStartAdjustNetworkModeForNR : nrEnabledForThisCarrier=" + zIsNREnabledForCarrier);
            if (zWasNREnabledAtLastAdjustment != zIsNREnabledForCarrier) {
                extTelephonyUtils.persistNRStatusAdjusted(subscriptionId, zIsNREnabledForCarrier);
                if (numberOfSlotsSupportNR() != 1 || subscriptionInfo.getSubscriptionId() == defaultDataSubscriptionId) {
                    setNetworkModePerNRStatus(subscriptionId, zIsNREnabledForCarrier);
                }
            }
        }
        onAdjustNetworkModeDone();
    }

    private void onAdjustNetworkModeDone() {
        logv("onAdjustNetworkModeDone");
        this.mWorkingInProgress.set(false);
        workOnNRConfigs();
    }

    private void setNetworkModePerNRStatus(int i, boolean z) {
        int networkTypeFromRaf = RadioAccessFamily.getNetworkTypeFromRaf((int) PhoneFactory.getPhone(SubscriptionManagerService.getInstance().getPhoneId(i)).getAllowedNetworkTypes(0));
        if (networkTypeFromRaf == -1) {
            logd("setNetworkModePerNRStatus currentNetworkMode = -1, ignore setNetworkModePerNRStatus now");
            return;
        }
        logd("setNetworkModePerNRStatus : currentNetworkMode = " + networkTypeFromRaf);
        int updatedNetworkModeWithNRStatus = getUpdatedNetworkModeWithNRStatus(networkTypeFromRaf, z);
        logd("setNetworkModePerNRStatus : updatedNetworkMode = " + updatedNetworkModeWithNRStatus);
        if (updatedNetworkModeWithNRStatus != networkTypeFromRaf) {
            logd("setNetworkModePerNRStatus sub=" + i + ", nrEnabled=" + z + ", mode=" + updatedNetworkModeWithNRStatus);
            PhoneFactory.getPhone(SubscriptionManager.getPhoneId(i)).setAllowedNetworkTypes(0, (long) RadioAccessFamily.getRafFromNetworkType(updatedNetworkModeWithNRStatus), null);
        }
    }

    private int getUpdatedNetworkModeWithNRStatus(int i, boolean z) {
        int rafFromNetworkType = RadioAccessFamily.getRafFromNetworkType(i);
        int networkTypeFromRaf = RadioAccessFamily.getNetworkTypeFromRaf(z ? rafFromNetworkType | InboundSmsTracker.DEST_PORT_FLAG_3GPP2_WAP_PDU : rafFromNetworkType & (-524289));
        logd("getUpdatedNetworkModeWithNRStatus networkMode=" + i + ", nrEnabled=" + z + ", rtnMode=" + networkTypeFromRaf);
        return networkTypeFromRaf;
    }

    private boolean isNREnabledForCarrier(int i) {
        PersistableBundle configForSubId;
        CarrierConfigManager carrierConfigManager = (CarrierConfigManager) this.mContext.getSystemService(CarrierConfigManager.class);
        if (carrierConfigManager != null && (configForSubId = carrierConfigManager.getConfigForSubId(i)) != null) {
            boolean z = !ArrayUtils.isEmpty(configForSubId.getIntArray("carrier_nr_availabilities_int_array"));
            logv("isNREnabledForCarrier : " + z);
            return z;
        }
        logv("isNREnabledForCarrier : not found. false");
        return false;
    }

    private void workOnNRConfigs() {
        ExtTelephonyUtils extTelephonyUtils;
        List<SubscriptionInfo> activeSubscriptions = getActiveSubscriptions();
        if (activeSubscriptions == null || activeSubscriptions.isEmpty()) {
            logv("workOnNRMode : no active sub.");
            return;
        }
        for (SubscriptionInfo subscriptionInfo : activeSubscriptions) {
            if (isNREnabledForCarrier(subscriptionInfo.getSubscriptionId()) && (extTelephonyUtils = PhoneFactory.getExtTelephonyUtils()) != null) {
                logv("workOnNRMode : adjustNRModeForSub " + subscriptionInfo.getSubscriptionId());
                extTelephonyUtils.adjustNRModeForSub(subscriptionInfo.getSubscriptionId());
                logv("workOnNRMode : adjustDSSForSub " + subscriptionInfo.getSubscriptionId());
                extTelephonyUtils.adjustDSSForSub(subscriptionInfo.getSubscriptionId(), this.mHandler);
            }
        }
    }

    private class NRSwitcherHandler extends Handler {
        public NRSwitcherHandler(Looper looper) {
            super(looper);
        }

        @Override // android.os.Handler
        public void handleMessage(Message message) {
            NRSwitcher.logd("handleMessage : " + message.what);
            int i = message.what;
            if (i == 1) {
                NRSwitcher.this.onCarrierConfigChanged();
                return;
            }
            if (i == 2) {
                NRSwitcher.this.onStartCorrectingNetworkMode();
                return;
            }
            if (i == 3) {
                NRSwitcher.this.onCheckPreferredNetworkSwitcherProgress();
            } else if (i == 4) {
                NRSwitcher.this.onStartAdjustNetworkModeForNR();
            } else {
                super.handleMessage(message);
            }
        }
    }

    private class NRSwitcherHandlerThread extends HandlerThread {
        public NRSwitcherHandlerThread(String str) {
            super(str);
        }

        @Override // android.os.HandlerThread
        protected void onLooperPrepared() {
            super.onLooperPrepared();
            NRSwitcher.this.mHandler = NRSwitcher.this.new NRSwitcherHandler(getLooper());
            NRSwitcher.this.registerReceiver();
        }
    }

    /* JADX INFO: Access modifiers changed from: private */
    public static void logd(String str) {
        if (Build.IS_DEBUGGABLE) {
            Rlog.d("NRSwitcher", str);
        }
    }

    private static void loge(String str) {
        Rlog.e("NRSwitcher", str);
    }
}
