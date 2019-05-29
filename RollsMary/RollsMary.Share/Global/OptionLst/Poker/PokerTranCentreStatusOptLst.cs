using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst.Poker {
    public class PokerTranCentreStatusOptLst {
        private static List<Option> _lst = new List<Option>();
        private static List<Option> _lstV2 = new List<Option>();
        private static List<Option> _lstV3 = new List<Option>();

        static PokerTranCentreStatusOptLst() {
            _lst.Add(new Option() { Key = "P", Title = Lang.txtWaitForApprove });
            _lst.Add(new Option() { Key = "O", Title = Lang.txtInComplete });
        }

        public static List<Option> Options { get { return _lst; } }
    }
}
