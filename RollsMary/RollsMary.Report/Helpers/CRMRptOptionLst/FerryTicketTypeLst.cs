using RollsMary.Base.Helpers;
using System.Linq;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class FerryTicketTypeLst : OptionLstBase {
        public FerryTicketTypeLst() {
            if (Options == null) {
                Options = Utils.GetLookupList("FERRY_TICKET_TYPE").Skip(1).ToList();
            }
        }
    }
}
