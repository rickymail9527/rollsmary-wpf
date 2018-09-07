using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class ExpSiteLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static ExpSiteLst() {
            if (SysInfo.mLookup.Count > 0 && __lst.Count == 0) {
                __lst = Func.Get_ValueSource("EXPSITE", false);

                __lstAll.Add(new Models.Option() { Key = "ALL", Title = Lang.global_txtAll });
                __lstAll.AddRange(__lst);

                __lst.Add(new Models.Option() { Key = "", Title = "" });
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