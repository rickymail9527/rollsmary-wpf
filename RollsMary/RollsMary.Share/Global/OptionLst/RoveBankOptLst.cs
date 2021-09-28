using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class RoveBankOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static RoveBankOptLst() {
            if (SysInfo.mLookup.Count > 0 && __lst.Count == 0) {
                __lst = Func.Get_ValueSource("ROVE_BANK", false);
            }

            if (SysInfo.mLookup.Count > 0 && __lstAll.Count == 0) {
                //__lstAll.Add(new Option() { Key = "", Title = Lang.global_txtSelectAll });
                __lstAll = Func.Get_ValueSource("ROVE_BANK", true);
            }
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }

        public static List<Option> OptionsAll {
            get {
                return __lstAll;
            }
        }
    }
}