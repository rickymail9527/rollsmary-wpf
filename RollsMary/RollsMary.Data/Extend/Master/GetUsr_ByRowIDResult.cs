using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.MasterContext {

    public partial class GetUsr_ByRowIDResult {
        private string _wConfPwd;

        [DataMember]
        public string wConfPwd {
            get { return _wConfPwd; }
            set {
                if (!string.Equals(_wConfPwd, value)) {
                    _wConfPwd = value;
                }
            }
        }

        private string _wNewPwd;

        [DataMember]
        public string wNewPwd {
            get { return _wNewPwd; }
            set {
                if (!string.Equals(_wNewPwd, value)) {
                    _wNewPwd = value;
                }
            }
        }
    }
}