using CRM.Share.Global.Constants;
using RollsMary.Base.Helpers;

namespace CRM.Report.Helpers.RptOptionLst {
    public class ShowCategoryLst : OptionLstBase {
        public ShowCategoryLst() {
            if (Options == null) {
                Options = Utils.GetLookupList(CRMConstant.ShowCategory);
            }
        }
    }
}
