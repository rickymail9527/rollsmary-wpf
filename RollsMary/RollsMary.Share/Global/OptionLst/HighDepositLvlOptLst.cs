using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class HighDepositLvlOptLst {
        private static List<Option> __lst = new List<Option>();

        static HighDepositLvlOptLst() {
            __lst.Add(new Option() { Key = "BIG", Title = Lang.txtAgentTypeHighDepositLvl_Big });
            __lst.Add(new Option() { Key = "HIGH", Title = Lang.txtAgentTypeHighDepositLvl_High });
            __lst.Add(new Option() { Key = "GIANT", Title = Lang.txtAgentTypeHighDepositLvl_Giant });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}