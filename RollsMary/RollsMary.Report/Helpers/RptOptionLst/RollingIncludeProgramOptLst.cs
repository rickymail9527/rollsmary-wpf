using RollsMary.Base.Helpers;

namespace RollsMary.Report.Helpers.RptOptionLst {
    class RollingIncludeProgramOptLst : OptionLstBase {
        public RollingIncludeProgramOptLst() {
            if (Options == null) {
                Options = Share.Global.OptionLst.RollingIncludeProgramOptLst.Options;
            }
        }
    }
}
