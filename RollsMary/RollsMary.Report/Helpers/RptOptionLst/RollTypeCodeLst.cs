using RollsMary.Base.Helpers;

namespace RollsMary.Report.Helpers.RptOptionLst {
    class RollTypeCodeLst : OptionLstBase {
        public RollTypeCodeLst() {
            if (Options == null) {
                Options = Share.Global.OptionLst.RollTypeCodeLst.Options;
            }
        }
    }
}
