using System.Collections.Generic;

namespace RollsMary.Share.Global.Constants {
    public static class AccountApplication {
        public enum MainType {
            PERMISSION_AND_REMARK,
            TEL_AND_ADDR,
            BOSS,
            MSG
        }

        public readonly static List<string> SUB_MANDATORY_MAIN_TYPE_LIST = new List<string>() {
            MainType.PERMISSION_AND_REMARK.ToString(), MainType.TEL_AND_ADDR.ToString(), MainType.BOSS.ToString(), MainType.MSG.ToString()
        };
    }
}
