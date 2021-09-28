using CRM.Share.Global.Constants;
using RollsMary.Base.Helpers;

namespace CRM.Report.Helpers.RptOptionLst {
    public class HeliSupplierLst : OptionLstBase {
        public HeliSupplierLst() {
            if (Options == null) {
                Options = Utils.GetLookupList(CRMConstant.HeliSupplier);
            }
        }
    }
}
