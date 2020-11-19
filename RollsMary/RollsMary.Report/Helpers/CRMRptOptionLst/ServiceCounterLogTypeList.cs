using System.Linq;
using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    class ServiceCounterLogTypeList : OptionLstBase {
        public ServiceCounterLogTypeList() {
            if (Options == null) {
                Options = Utils.GetLookupList("SERVICE_COUNTER_LOG").Skip(1).Where(x => new[] { "17", "15", "13", "14", "16", "20", "21", "25", "30", "29", "31", "32" }.Contains(x.Key)).ToList();
                Options.Add(new Option { Title = "001" + " - " + Lang.wUnqualified, Key = "001" });
                Options.Add(new Option { Title = "002" + " - " + Lang.wVehicleUnqualified, Key = "002" });
                Options.Add(new Option { Title = "003" + " - " + Lang.typeCOMPLAINTLST_Core, Key = "003" });
            }
        }
    }
}
