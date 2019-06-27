using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class LangTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static LangTypeLst() {
            __lst.Add(new Option() { Key = "zh-CN", Title = "zh-CN" });
            __lst.Add(new Option() { Key = "zh-TW", Title = "zh-TW" });
            __lst.Add(new Option() { Key = "en-US", Title = "en-US" });
            __lst.Add(new Option() { Key = "jp-JP", Title = "jp-JP" });
            __lst.Add(new Option() { Key = "ko-KO", Title = "ko-KO" });
            __lst.Add(new Option() { Key = "th-TH", Title = "th-TH" });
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