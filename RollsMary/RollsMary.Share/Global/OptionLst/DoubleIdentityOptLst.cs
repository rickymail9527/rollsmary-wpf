using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class DoubleIdentityOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static DoubleIdentityOptLst() {
            __lst.Add(new Option() { Key = "N", Title = Lang.txtFalse });
            __lst.Add(new Option() { Key = "Y", Title = Lang.txtTrue });
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }

        public static List<Option> OptionsAll {
            get {
                if (__lst.Count > 0 && __lstAll.Count == 0) {
                    __lstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
                    __lstAll.AddRange(__lst);
                }
                return __lstAll;
            }
        }
    }
}