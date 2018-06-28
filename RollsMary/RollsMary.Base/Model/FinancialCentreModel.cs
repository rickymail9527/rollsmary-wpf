using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;

namespace RollsMary.Base.Model {

    public class FinancialCentreModel : ModelBase {
        private FinancialDisplayType _DisplayType = FinancialDisplayType.ALL;
        public FinancialDisplayType pDisplayType { get { return _DisplayType; } set { _DisplayType = value; } }

        // Telebet Flow
        public string wSessionIDStr { get; set; }

        public long wSessionID { get; set; }

        public long wTelebetRowID { get; set; }

        public long wCustomerRID { get; set; }

        public decimal wAmount { get; set; }

        public string wCurrCode { get; set; }

        public long wPropsChipRowID { get; set; }

        public string wTranType { get; set; }

        public long wTelebetTranDtlRowID { get; set; }

        public string wFinancialServiceType { get; set; }

        public string wPropsChipAgentCodeIn { get; set; }

        public string wRemark { get; set; }

        public string wTelbCustomerID { get; set; }

        public string wBPlayRefNo { get; set; }

        public long wBPlayRowID { get; set; }

        public long wTelebetWalletRowID { get; set; }

        public ObservableCollection<TransferAgentModel> wTransferAgentData { get; set; }

        public string wFinancialActionType { get; set; }
    }
}