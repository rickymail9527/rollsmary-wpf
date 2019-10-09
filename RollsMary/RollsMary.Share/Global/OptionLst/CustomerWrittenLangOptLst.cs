using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CustomerWrittenLangOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static CustomerWrittenLangOptLst() {
            if (SysInfo.mLookup.Count > 0 && __lst.Count == 0) {
                __lst = Func.Get_ValueSourceByStartsWith("ACCT_WRITTEN", false);
            }

            if (SysInfo.mLookup.Count > 0 && __lstAll.Count == 0) {
                __lstAll.Add(new Option() { Key = String.Empty, Title = Lang.global_txtAll });
                __lstAll = Func.Get_ValueSourceByStartsWith("ACCT_WRITTEN", true);
            }
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }
    }
}