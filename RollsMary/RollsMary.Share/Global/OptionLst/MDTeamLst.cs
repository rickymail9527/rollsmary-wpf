using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class MDTeamLst {
        private static List<Option> __lst = new List<Option>();

        static MDTeamLst() {
            __lst.Add(new Option() { Key = "AGENT", Title = Lang.txtTeamAGENT });
            __lst.Add(new Option() { Key = "PLAYER", Title = Lang.txtTeamPLAYER });

        }

        public static List<Option> Options { get { return __lst; } }
    }
}
