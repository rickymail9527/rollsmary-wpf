using RollsMary.Base.Helpers;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class PokerChipCodeLst : OptionLstBase {
        public PokerChipCodeLst() {
            if (Options == null) {
                Options = Share.Global.OptionLst.ChipCodeLst.Options;
            }
        }
    }
}
