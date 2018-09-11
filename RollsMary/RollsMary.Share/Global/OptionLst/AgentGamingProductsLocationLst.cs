using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class AgentGamingProductsLocationLst {

        private static List<Option> __lst = new List<Option>();
        private static List<Option> __dlst = new List<Option>();

        static AgentGamingProductsLocationLst() {
            __lst.Add(new Option() { Key = "macau", Title = Lang.txtShort_macau, wDescr = Lang.txtMacau });
            __lst.Add(new Option() { Key = "manila", Title = Lang.txtShort_manila, wDescr = Lang.txtManila });
            __lst.Add(new Option() { Key = "korea", Title = Lang.txtShort_korea, wDescr = Lang.txtKorea });
            __lst.Add(new Option() { Key = "vietnam", Title = Lang.txtShort_vietnam, wDescr = Lang.txtVietnam });
            __lst.Add(new Option() { Key = "australia", Title = Lang.txtShort_australia, wDescr = Lang.txtMelbourne });
            __lst.Add(new Option() { Key = "FOREIGN", Title = Lang.txtShort_FOREIGN, wDescr = Lang.txtAbroad });
            __lst.Add(new Option() { Key = "cambodia", Title = Lang.txtShort_cambodia, wDescr = Lang.txtCambodia });

            __dlst.Add(new Option() { Key = "macau", Title = Lang.txtMacau, wDescr = Lang.txtMacau });
            __dlst.Add(new Option() { Key = "manila", Title = Lang.txtManila, wDescr = Lang.txtManila });
            __dlst.Add(new Option() { Key = "korea", Title = Lang.txtKorea, wDescr = Lang.txtKorea });
            __dlst.Add(new Option() { Key = "vietnam", Title = Lang.txtVietnam, wDescr = Lang.txtVietnam });
            __dlst.Add(new Option() { Key = "australia", Title = Lang.txtMelbourne, wDescr = Lang.txtMelbourne });
            __dlst.Add(new Option() { Key = "FOREIGN", Title = Lang.txtAbroad, wDescr = Lang.txtAbroad });
            __dlst.Add(new Option() { Key = "cambodia", Title = Lang.txtShort_cambodia, wDescr = Lang.txtCambodia });
        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> DetailOptions { get { return __dlst; } }
    }
}
