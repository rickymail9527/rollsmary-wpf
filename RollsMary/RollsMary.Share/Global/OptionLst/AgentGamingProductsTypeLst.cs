using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class AgentGamingProductsTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __mdlst = new List<Option>();

        static AgentGamingProductsTypeLst() {
            __lst.Add(new Option() { Key = "A", Title = "A", wDescr = Lang.txtANumber });
            __lst.Add(new Option() { Key = "B", Title = "B", wDescr = Lang.txtBNumber });
            __lst.Add(new Option() { Key = "Y", Title = Lang.txtShort_Operate, wDescr = Lang.global_txtIOUTraceIncl_Operate });
            //__lst.Add(new Option() { Key = "T", Title = Lang.txtShort_Telb, wDescr = Lang.txtTelbNum });

            __mdlst.AddRange(__lst);
            __mdlst.Add(new Option() { Key = "C", Title = "C", wDescr = Lang.txtCNY });
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> MDOptions { get { return __mdlst; } }
    }
}
