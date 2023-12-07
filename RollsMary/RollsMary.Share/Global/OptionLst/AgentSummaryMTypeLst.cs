using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentSummaryMTypeLst {
        private static List<Option> __lst = new List<Option>();

        static AgentSummaryMTypeLst() {
            __lst.Add(new Option() { Key = "ALL", Title = Lang.txtAll });
            __lst.Add(new Option() { Key = "IOU", Title = Lang.global_txtIOUTraceIncl_IOU });
            __lst.Add(new Option() { Key = "Y", Title = Lang.global_txtIOUTraceIncl_Operate });
            __lst.Add(new Option() { Key = "F", Title = Lang.global_txtIOUTraceIncl_Foreign });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}