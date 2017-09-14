using CRM.Share.Global.Constants;
using RollsMary.Base.Helpers;

namespace CRM.Report.Helpers.RptOptionLst {
    public class FerryTicketTypeLst : OptionLstBase {
        public FerryTicketTypeLst() {
            if (Options == null) {
                Options = Utils.GetLookupList(CRMConstant.FerryTicketType);
            }
        }
    }
}
