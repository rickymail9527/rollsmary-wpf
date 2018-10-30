using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class CashTypeOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static CashTypeOptLst() {
            __lst.Add(new Option() { Key = "CH", Title = Lang.typeCashType_CH });
            __lst.Add(new Option() { Key = "IOU", Title = Lang.typeCashType_IOU });
            __lst.Add(new Option() { Key = "F", Title = Lang.global_txtForeign });
            __lst.Add(new Option() { Key = "Y", Title = Lang.global_txtOperate });

            __lstAll.AddRange(__lst);
            __lstAll.Add(new Option() { Key = string.Empty, Title = Lang.global_txtAll });
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }
    }
}