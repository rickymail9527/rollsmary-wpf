using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class AccTypeWillUpDnOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static AccTypeWillUpDnOptLst() {
            __lst = new List<Option>();
            __lst.Add(new Option() { Key = "U", Title = Lang.txtAccTypeWillUp });
            __lst.Add(new Option() { Key = "D", Title = Lang.txtAccTypeWillDn });
            __lst.Add(new Option() { Key = "UD", Title = Lang.txtAccTypeWillUpDn });

            __lstAll.Add(new Option() { Key = string.Empty, Title = Lang.global_txtAll });
            __lstAll.AddRange(__lst);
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
