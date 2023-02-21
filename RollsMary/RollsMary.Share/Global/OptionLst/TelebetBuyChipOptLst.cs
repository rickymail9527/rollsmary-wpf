using System.Collections.Generic;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.OptionLst {
    public class TelebetBuyChipOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstNormal = new List<Option>();
        private static List<Option> __lstSecret = new List<Option>();
        private static List<Option> __lstSpecial = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static TelebetBuyChipOptLst() {
            __lst.Add(new Option() { Key = "A", Title = Lang.txtANumber });
            __lst.Add(new Option() { Key = "B", Title = Lang.txtBNumber });
            __lst.Add(new Option() { Key = "EG", Title = Lang.global_txtGROUPM });

            __lstNormal.Add(new Option() { Key = "A", Title = Lang.txtANumber });
            __lstNormal.Add(new Option() { Key = "B", Title = Lang.txtBNumber });

            __lstSecret.Add(new Option() { Key = "AB", Title = Lang.txtABPlay });
            __lstSecret.Add(new Option() { Key = "SECRET", Title = Lang.wIsSecretPlay });

            __lstSpecial.Add(new Option() { Key = "EG", Title = Lang.global_txtGROUPM });
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsNormal { get { return __lstNormal; } }

        public static List<Option> OptionsSpecial { get { return __lstSpecial; } }
        public static List<Option> OptionsSecret { get { return __lstSecret; } }

        public static List<Option> OptionsAll {
            get {
                if (__lstAll.Count == 0 && Options != null && Options.Count > 0) {
                    foreach (Option item in Options) {
                        __lstAll.Add(new Option() { Key = item.Key, Title = item.Title });
                    }
                    __lstAll.Insert(0, new Option() { Key = string.Empty, Title = Lang.global_txtAll });
                }
                return __lstAll;
            }
        }
    }
}
