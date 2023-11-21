using System.ComponentModel;

namespace RollsMary.Share.Models {

    public class EliteCustInfoModel : INotifyPropertyChanged {
        private string __wEliteCodeIn;

        private string __wCardNum;

        private string __wCName;

        private string __wEName;

        private string __wGender;

        private string __wID;

        private System.Nullable<System.DateTime> __wBirthDate;

        private string __wCountryCd;

        private string __wEmail;

        private string __wPhone;

        private string __wCompTel;

        private string __wCardType;

        private string __wStatus;

        private string __wCardStatus;

        private System.Nullable<decimal> __wMarkerGranted;

        private System.Nullable<decimal> __wCreditGrantedShare;

        private System.Nullable<decimal> __wCreditGrantedNonShare;

        private System.Nullable<decimal> __wPointShare;

        private System.Nullable<decimal> __wPointNonShare;

        public string wEliteCodeIn { get { return __wEliteCodeIn; } set { __wEliteCodeIn = value; } }

        public string wCardNum { get { return __wCardNum; } set { __wCardNum = value; } }

        public string wCName { get { return __wCName; } set { __wCName = value; } }

        public string wEName { get { return __wEName; } set { __wEName = value; } }

        public string wGender { get { return __wGender; } set { __wGender = value; } }

        public string wID { get { return __wID; } set { __wID = value; } }

        public System.Nullable<System.DateTime> wBirthDate { get { return __wBirthDate; } set { __wBirthDate = value; } }

        public string wCountryCd { get { return __wCountryCd; } set { __wCountryCd = value; } }

        public string wEmail { get { return __wEmail; } set { __wEmail = value; } }

        public string wPhone { get { return __wPhone; } set { __wPhone = value; } }

        public string wCompTel { get { return __wCompTel; } set { __wCompTel = value; } }

        public string wCardType { get { return __wCardType; } set { __wCardType = value; } }

        public string wStatus { get { return __wStatus; } set { __wStatus = value; } }

        public string wCardStatus { get { return __wCardStatus; } set { __wCardStatus = value; } }

        public System.Nullable<decimal> wMarkerGranted { get { return __wMarkerGranted; } set { __wMarkerGranted = value; } }

        public System.Nullable<decimal> wCreditGrantedShare { get { return __wCreditGrantedNonShare; } set { __wCreditGrantedNonShare = value; } }

        public System.Nullable<decimal> wCreditGrantedNonShare { get { return __wCreditGrantedShare; } set { __wCreditGrantedShare = value; } }

        public System.Nullable<decimal> wPointShare { get { return __wPointShare; } set { __wPointShare = value; } }

        public System.Nullable<decimal> wPointNonShare { get { return __wPointNonShare; } set { __wPointNonShare = value; } }

        public event System.ComponentModel.PropertyChangedEventHandler PropertyChanged;

        protected void RaisePropertyChanged(string propertyName) {
            System.ComponentModel.PropertyChangedEventHandler propertyChanged = this.PropertyChanged;
            if ((propertyChanged != null)) {
                propertyChanged(this, new System.ComponentModel.PropertyChangedEventArgs(propertyName));
            }
        }
    }
}