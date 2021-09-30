using RollsMary.Share.Global.OptionLst;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class AccTypeWillUpDnLst : RollsMary.Base.Helpers.OptionLstBase {
        public AccTypeWillUpDnLst() {
            if (Options == null) {
                Options = AccTypeWillUpDnOptLst.OptionsAll;
            }
        }
    }
}
