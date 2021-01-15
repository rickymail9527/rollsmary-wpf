using RollsMary.Base.Helpers;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class PokerCurrCodeLst : OptionLstBase {
        public PokerCurrCodeLst() {
            if (Options == null) {
                Options = Share.Global.OptionLst.CurrCodeLst.Options;
            }
        }
    }
}
