using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class TelebetTranSysStatusOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static TelebetTranSysStatusOptLst() {
            __lst.Add(new Option() { Key = "O", Title = Lang.txtStatusActive });
            __lst.Add(new Option() { Key = "C", Title = Lang.Action_Complete });
            __lst.Add(new Option() { Key = "F", Title = Lang.typeStatus_F });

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
