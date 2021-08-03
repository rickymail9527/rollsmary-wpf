
using System.Collections.Generic;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.OptionLst {

    public class RollingIncludeCheckoutSettleOptLst {
        private static List<Option> __lst = new List<Option>();

        static RollingIncludeCheckoutSettleOptLst() {
            __lst.Add(new Option() { Key = "N", Title = Lang.txtNotIncludeSettleTranInstant });
            __lst.Add(new Option() { Key = "Y", Title = Lang.txtIncludeSettleTranInstant });
            __lst.Add(new Option() { Key = "O", Title = Lang.txtOnlyIncludeSettleTranInstant });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}
