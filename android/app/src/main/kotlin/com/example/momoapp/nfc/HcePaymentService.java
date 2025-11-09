package com.yourcompany.yourapp.nfc;

import android.nfc.cardemulation.HostApduService;
import android.os.Bundle;
import android.util.Log;
import java.util.Arrays;

public class HcePaymentService extends HostApduService {
    private static final String TAG = "HcePaymentService";

    // SELECT AID APDU header
    private static final byte[] SELECT_APDU_HEADER = {
            (byte) 0x00, (byte) 0xA4, (byte) 0x04, (byte) 0x00
    };

    // Status codes
    private static final byte[] STATUS_SUCCESS = {(byte) 0x90, (byte) 0x00};
    private static final byte[] STATUS_FAILED = {(byte) 0x6F, (byte) 0x00};

    // Example payment data
    private static final String PAYMENT_MESSAGE = "PAYMENT:50.00|JohnDoe";

    @Override
    public byte[] processCommandApdu(byte[] commandApdu, Bundle extras) {
        Log.d(TAG, "Received APDU: " + Arrays.toString(commandApdu));

        if (isSelectAidApdu(commandApdu)) {
            Log.d(TAG, "AID selected. Sending payment data...");
            return concatArrays(PAYMENT_MESSAGE.getBytes(), STATUS_SUCCESS);
        }

        Log.d(TAG, "Unknown APDU command");
        return STATUS_FAILED;
    }

    private boolean isSelectAidApdu(byte[] apdu) {
        if (apdu == null || apdu.length < 4) return false;
        return Arrays.equals(Arrays.copyOfRange(apdu, 0, 4), SELECT_APDU_HEADER);
    }

    private byte[] concatArrays(byte[] a, byte[] b) {
        byte[] result = Arrays.copyOf(a, a.length + b.length);
        System.arraycopy(b, 0, result, a.length, b.length);
        return result;
    }

    @Override
    public void onDeactivated(int reason) {
        Log.d(TAG, "HCE service deactivated: " + reason);
    }
}