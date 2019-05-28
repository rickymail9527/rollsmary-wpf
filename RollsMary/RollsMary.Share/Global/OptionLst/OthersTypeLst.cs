using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class OthersTypeLst {
        private static List<Option> __list = new List<Option>();
        private static List<Option> __listAll = new List<Option>();

        static OthersTypeLst() {
            __list.Add(new Option() { Key = "SHARE", Title = Lang.wIsShareGrp });
            __list.Add(new Option() { Key = "AGENT", Title = Lang.txtAuthIndentityAgent });
        }

        public static List<Option> Options {
            get { return __list; }
        }

        public static List<Option> OptionsAll {
            get {
                if (__list.Count > 0 && __listAll.Count == 0) {
                    __listAll.AddRange(__list);
                    __listAll.Add(new Option() { Key = "", Title = Lang.txtAll });
                }
                return __listAll;
            }
        }
    }
}