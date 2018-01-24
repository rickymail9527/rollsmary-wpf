using RollsMary.Share.Models;
using System.Collections.Generic;


namespace RollsMary.Share.Global.OptionLst {
    public class AgentLevelStatusOptLst {
        private static List<Option> __lst = new List<Option>();
        static AgentLevelStatusOptLst() {
            __lst.Add(new Option() { Key = "U", Title = "/RollsMary.Share;Component/Resources/images/iconUp.png" });
            __lst.Add(new Option() { Key = "D", Title = "/RollsMary.Share;Component/Resources/images/iconDown.png" });
            __lst.Add(new Option() { Key = "E", Title = "/RollsMary.Share;Component/Resources/images/iconLevel.png" });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}
