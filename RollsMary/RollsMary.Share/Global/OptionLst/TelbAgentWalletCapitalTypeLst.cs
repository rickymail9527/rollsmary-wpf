using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class TelbAgentWalletCapitalTypeLst {
        private static List<Option> _lst = new List<Option>();

        static TelbAgentWalletCapitalTypeLst() {
            _lst.Add(new Option() { Key = "CHIPB", Title = Lang.txtEasyBetTypeCash });
            _lst.Add(new Option() { Key = "MARKER", Title = Lang.global_txtShowAgentSummaryMarker });

        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}