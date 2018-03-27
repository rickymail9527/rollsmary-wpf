using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class IntermediaryGamingYearsOptLst {
        private static List<Option> __lst = new List<Option>();

        static IntermediaryGamingYearsOptLst() {
            __lst.Add(new Option() { Key = "", Title = Lang.txtPleaseChoose });
            __lst.Add(new Option() { Key = "GY0", Title = Lang.wAgentCardCreditTypeNone });
            __lst.Add(new Option() { Key = "GY1", Title = Lang.typeLESSTHAN + "1" + Lang.year });
            __lst.Add(new Option() { Key = "GY2", Title = "1" + Lang.year + "-" + "3" + Lang.year });
            __lst.Add(new Option() { Key = "GY3", Title = "4" + Lang.year + "-" + "8" + Lang.year });
            __lst.Add(new Option() { Key = "GY4", Title = "9" + Lang.year + "-" + "14" + Lang.year });
            __lst.Add(new Option() { Key = "GY5", Title = "15" + Lang.year + Lang.txtAbove });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}