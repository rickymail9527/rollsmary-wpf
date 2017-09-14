using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class AgentGamingProductsLocationLst {

        private static List<Option> __lst = new List<Option>();

        static AgentGamingProductsLocationLst() {
            __lst.Add(new Option() { Key = "macau", Title = Lang.txtShort_macau, wDescr = Lang.txtMacau });
            __lst.Add(new Option() { Key = "manila", Title = Lang.txtShort_manila, wDescr = Lang.txtManila });
            __lst.Add(new Option() { Key = "korea", Title = Lang.txtShort_korea, wDescr = Lang.txtKorea });
            __lst.Add(new Option() { Key = "vietnam", Title = Lang.txtShort_vietnam, wDescr = Lang.txtVietnam });
            __lst.Add(new Option() { Key = "australia", Title = Lang.txtShort_australia, wDescr = Lang.txtMelbourne });
            __lst.Add(new Option() { Key = "FOREIGN", Title = Lang.txtShort_FOREIGN, wDescr = Lang.txtAbroad });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
