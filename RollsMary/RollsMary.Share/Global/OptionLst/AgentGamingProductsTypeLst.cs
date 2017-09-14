using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class AgentGamingProductsTypeLst {
        private static List<Option> __lst = new List<Option>();

        static AgentGamingProductsTypeLst() {
            __lst.Add(new Option() { Key = "A", Title = "A", wDescr = Lang.txtANumber });
            __lst.Add(new Option() { Key = "B", Title = "B", wDescr = Lang.txtBNumber });
            __lst.Add(new Option() { Key = "Y", Title = Lang.txtShort_Operate, wDescr = Lang.global_txtIOUTraceIncl_Operate });
            __lst.Add(new Option() { Key = "T", Title = Lang.txtShort_Telb, wDescr = Lang.txtTelbNum });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}
