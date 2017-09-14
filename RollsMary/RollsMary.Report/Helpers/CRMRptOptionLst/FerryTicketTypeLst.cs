using RollsMary.Base.Helpers;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class FerryTicketTypeLst : OptionLstBase {
        public FerryTicketTypeLst() {
            if (Options == null) {
                Options = Utils.GetLookupList("FERRY_TICKET_TYPE");
            }
        }
    }
}
