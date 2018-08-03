using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.ReportContext {
    public partial class GetSettleInstantPrintOutV3Result {
        private string _wFxRateStr;

        [DataMember]
        public string wFxRateStr {
            get {
                if (wTranType == "PT") {
                    return (wPt_CurrCode) + (" 1 : ") + (wPt_SettleCurrCode) + (" ") + (wPt_FxRateDaily ?? 1).ToString("#,##0.######");
                } else {
                    return "";
                }
            }
            set {; }
        }
    }
}
