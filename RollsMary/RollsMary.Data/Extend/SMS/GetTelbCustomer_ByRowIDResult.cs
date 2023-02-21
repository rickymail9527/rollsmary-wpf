using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SMSContext {

    public partial class GetTelbCustomer_ByRowIDResult {

        private string _wMaster = "N";
        private string _wSelected = "N";
        private string _wCageCName = "";
        private string _wCageEName = "";
        private decimal _wTelbCreditAvaliable = 0;
        private decimal _wTelbRolling = 0;
        private string _wTelbPassword = "";
        private string _wTelbShadowPassword = "";
        private string _wExtNo = "";
        private string _wSMSTitle_CName = "";
        private string _wSMSTitle_EName = "";
        private string _wWebsite = "";
        private bool _wShowRollingAmt = false;
        private decimal _wAmount = 0;


        [DataMember]
        public string wCageCName {
            get {
                return _wCageCName;
            }

            set {
                _wCageCName = value;
            }
        }
        [DataMember]
        public string wCageEName {
            get {
                return _wCageEName;
            }

            set {
                _wCageEName = value;
            }
        }
        [DataMember]
        public decimal wTelbCreditAvaliable {
            get {
                return _wTelbCreditAvaliable;
            }

            set {
                _wTelbCreditAvaliable = value;
            }
        }
        [DataMember]
        public decimal wTelbRolling {
            get {
                return _wTelbRolling;
            }

            set {
                _wTelbRolling = value;
            }
        }
        [DataMember]
        public string wTelbPassword {
            get {
                return _wTelbPassword;
            }

            set {
                _wTelbPassword = value;
            }
        }
        [DataMember]
        public string wTelbShadowPassword {
            get {
                return _wTelbShadowPassword;
            }

            set {
                _wTelbShadowPassword = value;
            }
        }
        [DataMember]
        public string wExtNo {
            get {
                return _wExtNo;
            }

            set {
                _wExtNo = value;
            }
        }
        [DataMember]
        public string wSMSTitle_CName {
            get {
                return _wSMSTitle_CName;
            }

            set {
                _wSMSTitle_CName = value;
            }
        }
        [DataMember]
        public string wSMSTitle_EName {
            get {
                return _wSMSTitle_EName;
            }

            set {
                _wSMSTitle_EName = value;
            }
        }
        [DataMember]
        public string wWebsite {
            get {
                return _wWebsite;
            }

            set {
                _wWebsite = value;
            }
        }
        [DataMember]
        public bool wShowRollingAmt {
            get {
                return _wShowRollingAmt;
            }

            set {
                _wShowRollingAmt = value;
            }
        }

        [DataMember]
        public decimal wAmount {
            get {
                return _wAmount;
            }

            set {
                _wAmount = value;
            }
        }
    }
}