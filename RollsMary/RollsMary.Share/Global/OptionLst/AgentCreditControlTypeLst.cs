using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentCreditControlTypeLst {
        private static List<Option> __lst = new List<Option>();

        static AgentCreditControlTypeLst() {
            __lst.Add(new Option() { Key = "ALL", Title = Lang.global_txtIOUTraceIncl_IOU + " + " + Lang.global_txtIOUTraceIncl_Operate + " + " + Lang.global_txtIOUTraceIncl_Foreign });
            __lst.Add(new Option() { Key = "IOU", Title = Lang.global_txtIOUTraceIncl_IOU });
            __lst.Add(new Option() { Key = "Y", Title = Lang.global_txtIOUTraceIncl_IOU + " + " + Lang.global_txtIOUTraceIncl_Operate });
            __lst.Add(new Option() { Key = "F", Title = Lang.global_txtIOUTraceIncl_IOU + " + " + Lang.global_txtIOUTraceIncl_Foreign });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}