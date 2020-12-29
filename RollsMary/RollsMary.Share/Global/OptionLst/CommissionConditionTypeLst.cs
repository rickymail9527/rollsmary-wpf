using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class CommissionConditionTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __Colorlst = new List<Option>();
        //wDescr = BG Color
        static CommissionConditionTypeLst() {
            __lst.Add(new Option() { Key = "SHARE", Title = Lang.txtShareCondition, wDescr = "#58B860" });
            __lst.Add(new Option() { Key = "AGENT", Title = Lang.txtAgentCondition, wDescr = "#E4B75D" });
            __lst.Add(new Option() { Key = "SPECIAL", Title = Lang.txtSPCondition, wDescr = "#F260B4" });

            Color_Options.Add(new Option() { Key = "SHARE", Title = "#58B860" });
            Color_Options.Add(new Option() { Key = "AGENT", Title = "#E4B75D" });
            Color_Options.Add(new Option() { Key = "SPECIAL", Title = "#F260B4" });


        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> Color_Options { get { return __Colorlst; } }
    }
}
