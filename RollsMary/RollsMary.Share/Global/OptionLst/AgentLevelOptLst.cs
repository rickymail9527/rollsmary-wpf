using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentLevelOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static AgentLevelOptLst() {
            if (SysInfo.mLookup.Count > 0 && __lst.Count == 0) {
                __lst = Func.Get_ValueSource("AGENTLEVEL", false);
            }

            if (SysInfo.mLookup.Count > 0 && __lstAll.Count == 0) {
                __lstAll = Func.Get_ValueSource("AGENTLEVEL", true);
            }
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }

        public static List<Option> OptionsAll {
            get {
                return __lstAll;
            }
        }
    }
}