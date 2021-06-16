using RollsMary.Share.Global;
using RollsMary.Share.Models;

namespace RollsMary.Base.Model.Flow {

    public class FlowFinancialCentreModel : ModelBase {
        public string wAgentCode_Display { get; set; }

        public string wTranType { get; set; }

        public string wCurrCode { get; set; }

        public decimal wCashChip { get; set; }

    }
}