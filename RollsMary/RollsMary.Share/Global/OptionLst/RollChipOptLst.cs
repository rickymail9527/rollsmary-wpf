using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class RollChipOptLst {
        private static List<Option> __lst = new List<Option>();

        public static List<Option> Options {
            get {
                if (SysInfo.mLookup.Count > 0 && __lst.Count == 0) {
                    __lst = Func.Get_ValueSource("ROLLCHIPOPT", false);
                }
                return __lst;
            }
        }
    }
}