using RollsMary.Base.Helpers;
using System.Linq;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class VoucherStatusLst : OptionLstBase {
        public VoucherStatusLst() {
            if (Options == null)
                Options = Utils.GetLookupList("VOUCHER_STATUS").Skip(1).ToList();
        }
    }
}
