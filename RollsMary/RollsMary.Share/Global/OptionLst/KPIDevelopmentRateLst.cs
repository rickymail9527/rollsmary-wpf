using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class KPIDevelopmentRateLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static KPIDevelopmentRateLst() {
            __lst.Add(new Option() { Key = "DEVELOP", Title = Lang.txtDevelopRatio });
            __lst.Add(new Option() { Key = "RETENTION", Title = Lang.txtRetentionRatio });

            __lstAll.Add(new Option() { Key = string.Empty, Title = Lang.global_txtAll });
            __lstAll.AddRange(__lst);

        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionsAll { get { return __lstAll; } }
    }
}
