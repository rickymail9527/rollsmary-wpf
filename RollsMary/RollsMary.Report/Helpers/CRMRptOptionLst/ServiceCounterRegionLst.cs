using RollsMary.Base.Helpers;
using System.Linq;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class ServiceCounterRegionLst : OptionLstBase {
        public ServiceCounterRegionLst() {
            if (Options == null)
                Options = Utils.GetLookupList("REGION").Skip(1).ToList();
        }
    }
}
