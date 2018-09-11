using System.ComponentModel;

namespace RollsMary.Marker.Model {
    public class IOUSplitModel : INotifyPropertyChanged {

        public event PropertyChangedEventHandler PropertyChanged;

        private void RaisePropertyChanged(string propertyName) {
            PropertyChangedEventHandler propertyChanged = PropertyChanged;
            if (propertyChanged != null)
                propertyChanged(this, new PropertyChangedEventArgs(propertyName));
        }

        //RollSource
        public long RowID { get; set; }
        //IOUSource
        public long wRefRID { get; set; }

        public string wRefNo { get; set; }


        private string __wAgentCodeIn = "";
        public string wAgentCodeIn { get { return __wAgentCodeIn; } set { __wAgentCodeIn = value; RaisePropertyChanged("wAgentCodeIn"); } }

        private string __wAgentCode_Display = "";
        public string wAgentCode_Display { get { return __wAgentCode_Display; } set { __wAgentCode_Display = value; RaisePropertyChanged("wAgentCode_Display"); } }

        private string __wAgentCName = "";
        public string wAgentCName { get { return __wAgentCName; } set { __wAgentCName = value; RaisePropertyChanged("wAgentCName"); } }

        private decimal __wDisplayAmount = 0;
        public decimal wDisplayAmount { get { return __wDisplayAmount; } set { __wDisplayAmount = value; RaisePropertyChanged("wDisplayAmount"); } }

        private decimal __wAmount = 0;
        public decimal wAmount { get { return __wAmount; } set { __wAmount = value; RaisePropertyChanged("wAmount"); } }

        private decimal __wPendingAmount = 0;
        public decimal wPendingAmount { get { return __wPendingAmount; } set { __wPendingAmount = value; RaisePropertyChanged("wPendingAmount"); } }

        private decimal __wTTLPendingAmount = 0;
        public decimal wTTLPendingAmount { get { return __wTTLPendingAmount; } set { __wTTLPendingAmount = value; RaisePropertyChanged("wTTLPendingAmount"); } }

        private decimal __wPenaltyRtnAmount = 0;
        public decimal wPenaltyRtnAmount { get { return __wPenaltyRtnAmount; } set { __wPenaltyRtnAmount = value; RaisePropertyChanged("wPenaltyRtnAmount"); } }

        private decimal __wPenaltyAmount = 0;
        public decimal wPenaltyAmount { get { return __wPenaltyAmount; } set { __wPenaltyAmount = value; RaisePropertyChanged("wPenaltyAmount"); } }

        private string __wTranType = "";
        public string wTranType { get { return __wTranType; } set { __wTranType = value; RaisePropertyChanged("wTranType"); } }

        private string __wRollSource = "";
        public string wRollSource { get { return __wRollSource; } set { __wRollSource = value; RaisePropertyChanged("wRollSource"); } }

        private string __wIOUSource = "";
        public string wIOUSource { get { return __wIOUSource; } set { __wIOUSource = value; RaisePropertyChanged("wIOUSource"); } }

        private int __wCreditDay = 20;
        public int wCreditDay { get { return __wCreditDay; } set { __wCreditDay = value; RaisePropertyChanged("wCreditDay"); } }

        private decimal? __wPenaltyRate = 1;
        public decimal? wPenaltyRate { get { return __wPenaltyRate; } set { __wPenaltyRate = value; RaisePropertyChanged("wPenaltyRate"); } }

        private string __wBadDebt = "N";
        public string wBadDebt { get { return __wBadDebt; } set { __wBadDebt = value; RaisePropertyChanged("wBadDebt"); } }

        private string __wConditionType = "NORMAL";
        public string wConditionType { get { return __wConditionType; } set { __wConditionType = value; RaisePropertyChanged("wConditionType"); } }

        private string __wContractNo = "";
        public string wContractNo { get { return __wContractNo; } set { __wContractNo = value; RaisePropertyChanged("wContractNo"); } }

        private decimal __wMaxIOUHoldAmt = 0;
        public decimal wMaxIOUHoldAmt { get { return __wMaxIOUHoldAmt; } set { __wMaxIOUHoldAmt = value; RaisePropertyChanged("wMaxIOUHoldAmt"); } }

        private decimal __wTTLMaxIOUHoldAmt = 0;
        public decimal wTTLMaxIOUHoldAmt { get { return __wTTLMaxIOUHoldAmt; } set { __wTTLMaxIOUHoldAmt = value; RaisePropertyChanged("wTLLMaxIOUHoldAmt"); } }
    }
}
