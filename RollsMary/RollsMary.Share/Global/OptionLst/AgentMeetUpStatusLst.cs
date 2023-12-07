using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class AgentMeetUpStatusLst {
        private static List<Option> __lst = new List<Option>();

        static AgentMeetUpStatusLst() {
            __lst.Add(new Option() { Key = "A", Title = Lang.txtCOMPStatusA, wDescr = "#55b85d" });
            __lst.Add(new Option() { Key = "PENDING", Title = Lang.txtCOMPStatusPending, wDescr = "#F0E68C" });




        }
        public static List<Option> Options { get { return __lst; } }
    }


}
