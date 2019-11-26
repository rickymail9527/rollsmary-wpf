using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentLineGrpType {
        private static List<Option> __lst = new List<Option>();

        static AgentLineGrpType() {
            __lst.Add(new Option() { Key = "F", Title = "F" });
            __lst.Add(new Option() { Key = "P", Title = "P" });
            __lst.Add(new Option() { Key = "Q", Title = "Q" });
            __lst.Add(new Option() { Key = "V", Title = "V" });
            __lst.Add(new Option() { Key = "R", Title = "R" });
            __lst.Add(new Option() { Key = "Z", Title = "Z" });
            __lst.Add(new Option() { Key = "C", Title = "C" });
            __lst.Add(new Option() { Key = "D", Title = "D" });
            __lst.Add(new Option() { Key = "O", Title = "O" });
            __lst.Add(new Option() { Key = "J", Title = "J" });
            __lst.Add(new Option() { Key = "外OW", Title = "外OW" });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
