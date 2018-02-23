using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;

namespace RollsMary.Base.Model.Flow {

    public class FlowChipModel : ModelBase {

        public string wAgentCode_Display { get; set; }

        public string wTranType { get; set; }

        public string wRefNo { get; set; }

        public decimal wCashChip { get; set; }

        public string wCurrCode { get; set; }

        public decimal wAmount { get; set; }

        public string wFinancialServiceType { get; set; }

        public string wPropsChipAgentCodeIn { get; set; }

        public string wRemark { get; set; }


        public FinancialDisplayType pDisplayType { get; set; }

    }
}