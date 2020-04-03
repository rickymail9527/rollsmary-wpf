using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class RollTypeOptLst {
        private static List<Option> __lst = new List<Option>();

        static RollTypeOptLst() {

            __lst.Add(new Option() { Key = "IOU", Title = Lang.global_txtShowAgentSummaryMarker });
            __lst.Add(new Option() { Key = "CHIPI", Title = Lang.txtRollType_CHIPI });
            __lst.Add(new Option() { Key = "CASH", Title = Lang.global_txtRollTypeCodeCash });
            __lst.Add(new Option() { Key = "CHIPB", Title = Lang.ChipTranTypeB });
            __lst.Add(new Option() { Key = "CHIPC", Title = Lang.wCashChip });
            __lst.Add(new Option() { Key = "CHIPNN", Title = Lang.txtNNChip });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
