using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class AgentIdentityDtlV2Lst {

        private static List<Option> __lst = new List<Option>();
        private static List<Option> __Colorlst = new List<Option>();
        //wDescr = BG Color
        static AgentIdentityDtlV2Lst() {
            __lst.Add(new Option() { Key = "SHARE", Title = Lang.global_txtAgentTypeShare, wDescr = "#b9a46d" });
            __lst.Add(new Option() { Key = "SEC_SHARE ", Title = Lang.global_txtShareS2, wDescr = "#b9a46d" });
            __lst.Add(new Option() { Key = "AGENT", Title = Lang.wAgent, wDescr = "#55b85d" });
            __lst.Add(new Option() { Key = "CREDIT_AGENT", Title = Lang.txtCreditAgent, wDescr = "#55b85d" });
            __lst.Add(new Option() { Key = "GAMBLERS", Title = Lang.txtPlayer, wDescr = "#f460b5" });
            __lst.Add(new Option() { Key = "CREDIT_GAMBLERS", Title = Lang.txtCreditPlayer, wDescr = "#f460b5" });
            __lst.Add(new Option() { Key = "SEC_AGENT", Title = Lang.txtSecoundlineAgent, wDescr = "#39d1db" });
            __lst.Add(new Option() { Key = "SEC_CREDIT_AGENT", Title = Lang.txtSecoundlineCreditAgent, wDescr = "#39d1db" });
            __lst.Add(new Option() { Key = "SEC_GAMBLERS", Title = Lang.txtSecoundlineplayer, wDescr = "#39d1db" });
            __lst.Add(new Option() { Key = "SEC_CREDIT_GAMBLERS", Title = Lang.txtSecoundlineCreditplayer, wDescr = "#39d1db" });

            __Colorlst.Add(new Option() { Key = "SHARE", Title = "#b9a46d" });
            __Colorlst.Add(new Option() { Key = "SEC_SHARE ", Title = "#b9a46d" });
            __Colorlst.Add(new Option() { Key = "AGENT", Title = "#55b85d" });
            __Colorlst.Add(new Option() { Key = "CREDIT_AGENT", Title = "#55b85d" });
            __Colorlst.Add(new Option() { Key = "GAMBLERS", Title = "#f460b5" });
            __Colorlst.Add(new Option() { Key = "CREDIT_GAMBLERS", Title = "#f460b5" });
            __Colorlst.Add(new Option() { Key = "SEC_AGENT", Title = "#39d1db" });
            __Colorlst.Add(new Option() { Key = "SEC_CREDIT_AGENT", Title = "#39d1db" });
            __Colorlst.Add(new Option() { Key = "SEC_GAMBLERS", Title = "#39d1db" });
            __Colorlst.Add(new Option() { Key = "SEC_CREDIT_GAMBLERS", Title = "#39d1db" });

        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> Options_Color { get { return __Colorlst; } }
    }

}
