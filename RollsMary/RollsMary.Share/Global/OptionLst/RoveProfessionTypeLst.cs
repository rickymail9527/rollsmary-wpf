using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class RoveProfessionTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static RoveProfessionTypeLst() {
            __lst.Add(new Option { Key = "10", Title = "管理層" });
            __lst.Add(new Option { Key = "20", Title = "專業人仕" });
            __lst.Add(new Option { Key = "30", Title = "合作人" });
            __lst.Add(new Option { Key = "40", Title = "私營生意人" });
            __lst.Add(new Option { Key = "50", Title = "受僱" });
            __lst.Add(new Option { Key = "99", Title = "其他" });

            __lstAll.Add(new Models.Option { Key = "", Title = "--- " + Lang.txtStatusPlsSelect + " ---" });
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