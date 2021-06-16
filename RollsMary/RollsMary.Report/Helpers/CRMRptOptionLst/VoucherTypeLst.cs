using RollsMary.Base.Helpers;
using System.Linq;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class VoucherTypeLst : OptionLstBase {
        public VoucherTypeLst() {
            if (Options == null)
                Options = Utils.GetLookupList("VOUCHER_TYPE").Skip(1).ToList();
        }
    }
}
