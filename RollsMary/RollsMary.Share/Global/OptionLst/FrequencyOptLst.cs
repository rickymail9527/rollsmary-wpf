using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class FrequencyOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        public static List<Option> Options {
            get {
                if (SysInfo.mLookup.Count > 0 && __lst.Count == 0) {
                    __lst = Func.Get_ValueSource("ACCT_OVERSEAS_F", false);
                }
                return __lst;
            }
        }

        public static List<Option> OptionsAll {
            get {
                if (SysInfo.mLookup.Count > 0 && __lstAll.Count == 0) {
                    __lstAll = Func.Get_ValueSource("ACCT_OVERSEAS_F", true);
                }
                return __lstAll;
            }
        }
    }
}