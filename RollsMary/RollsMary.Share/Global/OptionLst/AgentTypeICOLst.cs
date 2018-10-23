using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentTypeICOLst {
        private static List<Option> __lst = new List<Option>();

        static AgentTypeICOLst() {
            __lst.Add(new Option() { Key = "AGENT", Title = "/RollsMary.Share;Component/Resources/images/icoCRMBossGrey.png" });
            __lst.Add(new Option() { Key = "AUTH", Title = "/RollsMary.Share;Component/Resources/images/icoCRMPartnerGrey.png" });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}