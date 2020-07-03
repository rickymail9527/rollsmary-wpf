using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class TelbBPlayRatioOptLst {
        private static List<Option> __lst = new List<Option>();

        static TelbBPlayRatioOptLst() {
            __lst.Add(new Option() { KeyID = 0, Key = "0", Title = Lang.txtTelbBPlayRatio_0 });
            __lst.Add(new Option() { KeyID = 50, Key = "50.0000", Title = Lang.txtTelbBPlayRatio_50 });
            __lst.Add(new Option() { KeyID = 100, Key = "100.0000", Title = Lang.txtTelbBPlayRatio_100 });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
