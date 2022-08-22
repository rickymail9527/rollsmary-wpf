using System.Collections.Generic;

namespace RollsMary.Share.Global.Constants {
    public static class CreditControlAsset {
        public readonly static List<CreditControlAssetStatus> VALID_STATUS_LIST = new List<CreditControlAssetStatus>() {
            CreditControlAssetStatus.ACTIVE, CreditControlAssetStatus.TERMINATED
        };
    }
}
