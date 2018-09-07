using RollsMary.Share.Global.Constants;

namespace RollsMary.Share.Models {

    public class FinancialDisplayModel {
        public FinancialDisplayType DisplayType { get; set; }

        public string[] wServiceType { get; set; }

        public string[] wTranType { get; set; }
                
    }
}