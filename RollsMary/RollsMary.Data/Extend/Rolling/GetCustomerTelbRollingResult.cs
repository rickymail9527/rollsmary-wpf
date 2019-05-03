using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.RollingContext {

    public partial class GetCustomerTelbRollingResult {
        private decimal _wRolling = 0;

        [DataMember]
        public decimal wRolling {
            get {
                return _wRolling;
            }
            set { _wRolling = value; }
        }

        private string _wZoneCageCodeIn = "";

        [DataMember]
        public string wZoneCageCodeIn {
            get {
                return _wZoneCageCodeIn;
            }
            set { _wZoneCageCodeIn = value; }
        }

        private string _wChipCode = "";

        [DataMember]
        public string wChipCode {
            get {
                return _wChipCode;
            }
            set { _wChipCode = value; }
        }

        private string _wCurrCode = "";

        [DataMember]
        public string wCurrCode {
            get {
                return _wCurrCode;
            }
            set { _wCurrCode = value; }
        }
    }
}