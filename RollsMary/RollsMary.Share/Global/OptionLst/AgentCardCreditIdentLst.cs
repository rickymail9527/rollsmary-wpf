using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentCardCreditIdentLst {
        private static List<Option> __lst = new List<Option>();

        static AgentCardCreditIdentLst() {
            __lst.Add(new Option() { Key = "NONAUTH", Title = "非戶口身份" });
            __lst.Add(new Option() { Key = "AGENT", Title = "戶主" });
            __lst.Add(new Option() { Key = "AUTH", Title = "授權人" });
            __lst.Add(new Option() { Key = "BOSS", Title = "幕後老闆" });
            __lst.Add(new Option() { Key = "CLIENT", Title = "客人" });
            __lst.Add(new Option() { Key = "MDBOSS", Title = "幕佬-MD提供" });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}