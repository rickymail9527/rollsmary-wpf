using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class MDChartSelectTypeLst {
        private static List<Option> __lst = new List<Option>();

        static MDChartSelectTypeLst() {
            __lst.Add(new Option() { Key = MDChartGroupPercentBy.GroupAgentCnt.ToString(), Title = Lang.global_txtAgent });
            __lst.Add(new Option() { Key = MDChartGroupPercentBy.GroupAmt.ToString(), Title = Lang.global_txtRollTran });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}