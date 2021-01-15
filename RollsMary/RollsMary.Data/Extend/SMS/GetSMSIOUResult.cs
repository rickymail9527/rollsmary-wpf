using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SMSContext {

    public partial class GetSMSIOUResult {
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