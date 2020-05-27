using RollsMary.Share.Resources;

namespace RollsMary.Share.Models {

    public class SUNAppQRCodeDtlModel {
        public string serviceNo { get; set; }
        public string agentCode { get; set; }
        public string agentName { get; set; }
        public string agentTypeCode { get; set; }
        public string currencyCode { get; set; }
        public int? serviceType { get; set; }
        public string serviceTypeName {
            get {
                switch (serviceType) {
                    case 1:
                        return Lang.global_fnNewMarker;
                    case 2:
                        return Lang.txtDeposit;
                    case 3:
                        return Lang.txtWithdrawal;
                    case 4:
                        return Lang.txtSMSSCMv3BuyChip;
                    case 5:
                        return Lang.txtAddCapital;
                    case 6:
                        return Lang.global_txtShowAgentSummaryCommPay;
                    default:
                        return "";
                }
            }
        }
        public string openType { get; set; }

        private decimal? _amount = 0;
        public decimal? amount {
            get {
                return _amount??0;
            } set {
                _amount = value;
            }
        }
        public string remarks { get; set; }

        private string _authorName = "";
        public string authorName {
            get {
                return string.IsNullOrEmpty(_authorName) ? "" : _authorName;
            }
            set {
                _authorName = value;
            }
        }

        public string agentSysName { get; set; }

        public int seqNo { get; set; }

    }
}