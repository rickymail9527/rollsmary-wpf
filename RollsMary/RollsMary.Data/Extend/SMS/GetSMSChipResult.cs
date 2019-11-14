using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SMSContext {

    public partial class GetSMSChipResult {
        private decimal _wChipTranCompanyTotalAmount;

        [DataMember]
        public decimal wChipTranCompanyTotalAmount {
            get {
                return (wCashChipAmtGroup ?? 0) + (wNNChipAmtGroup ?? 0);
            }
            set {
                _wChipTranCompanyTotalAmount = value;
            }
        }

        private string _wRemarkStr;

        [DataMember]
        public string wRemarkStr {
            get {
                if (wBPlayIsSecretPlay == 'Y' || (wRemark ?? "") == "") {
                    return "";
                }
                else {
                    return wRemark;
                }
            }
            set {
                _wRemarkStr = value;
            }
        }
    }
}