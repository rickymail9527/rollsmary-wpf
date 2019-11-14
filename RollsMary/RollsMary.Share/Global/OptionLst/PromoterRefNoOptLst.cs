using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class PromoterRefNoOptLst {
        private static List<Option> __lst = new List<Option>();

        static PromoterRefNoOptLst() {
            if (SysInfo.mLookup.Count > 0 && __lst.Count == 0) {
                __lst = Func.Get_ValueSource("PROMOTER_REFNO", false);
            }
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }
    }
}
