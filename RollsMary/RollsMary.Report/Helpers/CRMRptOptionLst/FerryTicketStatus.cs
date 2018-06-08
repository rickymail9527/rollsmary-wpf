using RollsMary.Base.Helpers;
using System.Linq;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class FerryTicketStatus : OptionLstBase {
        public FerryTicketStatus() {
            if (Options == null)
                Options = Utils.GetLookupList("FERRY_TICKET_STATUS").Skip(1).ToList();
        }
    }
}
