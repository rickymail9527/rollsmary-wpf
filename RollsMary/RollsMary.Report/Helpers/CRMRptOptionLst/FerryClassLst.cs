using RollsMary.Base.Helpers;
using System.Linq;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class FerryClassLst : OptionLstBase {
        public FerryClassLst() {
            if (Options == null)
                Options = Utils.GetLookupList("FERRY_CLASS").Skip(1).ToList();
        }
    }
}
