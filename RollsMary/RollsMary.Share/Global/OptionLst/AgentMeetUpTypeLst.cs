using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class AgentMeetUpTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static AgentMeetUpTypeLst() {
            __lst.Add(new Option() { Key = "MD_CONTACT", Title = Lang.txtAgentMeetUp });
            __lst.Add(new Option() { Key = "COLD_CALL", Title = Lang.txtCOLD_CALL });
            __lst.Add(new Option() { Key = "COMP", Title = Lang.txtCOMP });


            __lstAll.Add(new Option() { Key = string.Empty, Title = Lang.global_txtAll });
            __lstAll.AddRange(__lst);
        }
        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }
    }

}
