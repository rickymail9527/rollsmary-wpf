using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System.Linq;

namespace RollsMary.Rolling.RollingService {
    public partial class GetCounterRollingPrincipalDtlForRollingCentreResult {

        public string wTranType_Display {
            get {

                string rtn = "";
                if (wTranType == "CASH") {
                    rtn =  Lang.txtCash;
                } else {                    
                    foreach (var item in wTranType.Split(',')) {
                        rtn = (rtn == "" ? "" : ",") + RollIOUTranTypeLst.Options.Where(q => q.Key == item).Select(s => s.Title).FirstOrDefault();
                    }
                }
                
                return rtn;
            }
        }
    }

}
