using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class ScheduleLocationOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static ScheduleLocationOptLst() {
            __lst.Add(new Option() { Key = "Macau", Title = Lang.txtMacau });
            __lst.Add(new Option() { Key = "Manila", Title = Lang.txtManila });
            __lst.Add(new Option() { Key = "Australia", Title = Lang.txtAustralia });
            __lst.Add(new Option() { Key = "Korea", Title = Lang.txtKorea });
            __lst.Add(new Option() { Key = "Vietnam", Title = Lang.txtVietnam });
            __lst.Add(new Option() { Key = "Other", Title = Lang.txtOther });

            __lstAll.Add(new Option() { Title = Lang.txtAll, Key = "", KeyID = 0 });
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
