using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class SuccessFailLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static SuccessFailLst() {
            __lst.Add(new Option() { Key = "Y", Title = Lang.txtSMSStatus_C1 });
            __lst.Add(new Option() { Key = "N", Title = Lang.txtSMSStatus_F });

            __lstAll.Add(new Option() { Key = string.Empty, Title = Lang.global_txtAll });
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
