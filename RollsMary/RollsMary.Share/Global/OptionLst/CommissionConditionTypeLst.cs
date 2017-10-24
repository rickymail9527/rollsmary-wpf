using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class CommissionConditionTypeLst {
        private static List<Option> __lst = new List<Option>();
        //wDescr = BG Color
        static CommissionConditionTypeLst() {
            __lst.Add(new Option() { Key = "", Title = Lang.txtShareCondition, wDescr = "#55b85d" });
            __lst.Add(new Option() { Key = "", Title = Lang.txtAgentCondition, wDescr = "#e6b856" });
            __lst.Add(new Option() { Key = "", Title = Lang.txtSPCondition, wDescr = "#f460b5" });


        }

        public static List<Option> Options { get { return __lst; } }
    }
}
