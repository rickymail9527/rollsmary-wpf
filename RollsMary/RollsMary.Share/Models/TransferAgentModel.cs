using System.ComponentModel;

namespace RollsMary.Share.Models {
    public class TransferAgentModel : INotifyPropertyChanged {

        private string __wAgentCodeIn;
        private string __wAgentCodeDisplay;
        private string __wAgentCode;
        private string __wCName;
        private string __wCurrCode;
        private decimal __wAmount;
        private string __wRemark;

        public string wAgentCodeIn { get { return __wAgentCodeIn; } set { __wAgentCodeIn = value; RaisePropertyChanged("wAgentCodeIn"); } }
        public string wAgentCodeDisplay { get { return __wAgentCodeDisplay; } set { __wAgentCodeDisplay = value; RaisePropertyChanged("wAgentCodeDisplay"); } }
        public string wAgentCode { get { return __wAgentCode; } set { __wAgentCode = value; RaisePropertyChanged("wAgentCode"); } }
        public string wCName { get { return __wCName; } set { __wCName = value; RaisePropertyChanged("wCName"); } }
        public string wCurrCode { get { return __wCurrCode; } set { __wCurrCode = value; RaisePropertyChanged("wCurrCode"); } }
        public decimal wAmount { get { return __wAmount; } set { __wAmount = value; RaisePropertyChanged("wAmount"); } }
        public string wRemark { get { return __wRemark; } set { __wRemark = value; RaisePropertyChanged("wRemark"); } }

        public event System.ComponentModel.PropertyChangedEventHandler PropertyChanged;

        protected void RaisePropertyChanged(string propertyName) {
            System.ComponentModel.PropertyChangedEventHandler propertyChanged = this.PropertyChanged;
            if ((propertyChanged != null)) {
                propertyChanged(this, new System.ComponentModel.PropertyChangedEventArgs(propertyName));
            }
        }
    }
}
