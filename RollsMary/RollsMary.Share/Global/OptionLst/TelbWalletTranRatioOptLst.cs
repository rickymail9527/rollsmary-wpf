using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class TelbWalletTranRatioOptLst {

        private static List<Option> __HKDLst = new List<Option>();
        private static List<Option> __CNYLst = new List<Option>();
        static TelbWalletTranRatioOptLst() {
            __HKDLst.Add(new Option() { Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
            __HKDLst.Add(new Option() { Key = "50.0000", Title = "50%" });
            __HKDLst.Add(new Option() { Key = "86.0000", Title = "86%" });

            __CNYLst.Add(new Option() { Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
            __CNYLst.Add(new Option() { Key = "50.0000", Title = "50%" });
            __CNYLst.Add(new Option() { Key = "88.0000", Title = "88%" });
        }
        public static List<Option> OptionsHKD { get { return __HKDLst; } }
        public static List<Option> OptionsCNY { get { return __CNYLst; } }
    }
}
