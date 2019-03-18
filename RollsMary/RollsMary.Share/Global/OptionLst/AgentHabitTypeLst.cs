using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class AgentHabitTypeLst {

        private static List<Option> __lst = new List<Option>();

        static AgentHabitTypeLst() {
            __lst.Add(new Option() { Key = "", Title = Lang.global_txtAll });
            __lst.Add(new Option() { Key = "02EAT", Title = Lang.txtEat });
            __lst.Add(new Option() { Key = "03ACCOMODATION", Title = Lang.txtLive });
            __lst.Add(new Option() { Key = "04TRAVEL", Title = Lang.txtWalk });
            __lst.Add(new Option() { Key = "05SHOPPING", Title = Lang.txtShopping });
            __lst.Add(new Option() { Key = "06ENTERTAINMENT", Title = Lang.txtFun });
            __lst.Add(new Option() { Key = "07HABIT", Title = Lang.txtHabit });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
