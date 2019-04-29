using RollsMary.Base.Helpers;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class ShowTicketTypeLst : OptionLstBase {
        public ShowTicketTypeLst() {
            if (Options == null) {
                Options = Utils.GetLookupList("SHOW_CATEGORY");
            }
        }
    }
}
