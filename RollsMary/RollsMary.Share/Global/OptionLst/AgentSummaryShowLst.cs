using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentSummaryShowLst {
        private static List<Option> __lst = new List<Option>();

        static AgentSummaryShowLst() {
            //__lst.Add(new Option() { Key = "A", Title = Lang.txtAll });   // Remark , request by boss 2017/05/09
            __lst.Add(new Option() { Key = "M", Title = Lang.global_txtShowAgentSummaryMarker });
            __lst.Add(new Option() { Key = "T", Title = Lang.global_txtShowAgentSummaryTransaction });
            __lst.Add(new Option() { Key = "C", Title = Lang.global_txtShowAgentSummaryCommPay });
            __lst.Add(new Option() { Key = "O", Title = Lang.global_txtShowAgentSummaryOrderService });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}