using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SettlementContext {

    public partial class GetSettleTranMgmDtlResult {
        private int? _wToCompNo;
        private string _wToLocation;
        private string _wToCurrCode;
        private string _wToCageCodeIn;
        private string _wRateType;
        private string _wOrgAgentCodeIn;

        [DataMember]
        public int? wToCompNo {
            get {
                return _wToCompNo ?? wCompNo ?? 0;
            }
            set {
                _wToCompNo = value;
            }
        }

        [DataMember]
        public string wToLocationGrp {
            get {
                return string.IsNullOrEmpty(_wToLocation) ? wLocationGrp : _wToLocation;
            }
            set {
                _wToLocation = value;
            }
        }

        [DataMember]
        public string wToCurrCode {
            get {
                return string.IsNullOrEmpty(_wToCurrCode) ? wCurrCode : _wToCurrCode;
            }
            set {
                _wToCurrCode = value;
            }
        }

        [DataMember]
        public string wToCageCodeIn {
            get {
                return string.IsNullOrEmpty(_wToCageCodeIn) ? wCageCodeIn : _wToCageCodeIn;
            }
            set {
                _wToCageCodeIn = value;
            }
        }

        [DataMember]
        public string wRateType {
            get {
                return string.Empty;
            }
            set {
                _wRateType = value;
            }
        }

        [DataMember]
        public string wOrgAgentCodeIn {
            get {
                return _wOrgAgentCodeIn;
            }
            set {
                _wOrgAgentCodeIn = value;
            }
        }
    }
}