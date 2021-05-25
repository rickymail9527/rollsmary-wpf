using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class RollPlayTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static RollPlayTypeLst() {
            __lst.Add(new Option() { Key = "LIVE", Title = Lang.typeBPlayMethod_Live });
            //__lst.Add(new Option() { Key = "TEL", Title = Lang.typeBPlayMethod_Tel });
        }

        public static List<Option> Options { get { return __lst; } }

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