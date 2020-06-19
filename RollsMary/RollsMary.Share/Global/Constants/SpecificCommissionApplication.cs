using System.Collections.Generic;

namespace RollsMary.Share.Global.Constants {
    public class SpecificCommissionApplication {
        public enum MAIN_TYPE {
            CASH_COND,
            SHARE_COND,
            POINT_TO_COMM
        }
        public static readonly List<MAIN_TYPE> CONDITION_LIST = new List<MAIN_TYPE>() {
            MAIN_TYPE.CASH_COND, MAIN_TYPE.SHARE_COND
        };
        public static readonly List<MAIN_TYPE> COMMISSION_LIST = new List<MAIN_TYPE>() {
            MAIN_TYPE.POINT_TO_COMM
        };
    }
}
