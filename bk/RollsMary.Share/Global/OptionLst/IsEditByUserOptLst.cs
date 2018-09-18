using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class IsEditByUserOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static IsEditByUserOptLst() {
            __lst.Add(new Option() { Key = "0", Title = Lang.txtCannotEditByUser });
            __lst.Add(new Option() { Key = "1", Title = Lang.txtCanEditByUser });

            __lstAll.Add(new Option() { Key = "-1", Title = Lang.global_txtAll });
            __lstAll.AddRange(__lst);
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll {
            get {
                return __lstAll;
            }
        }
    }
}
