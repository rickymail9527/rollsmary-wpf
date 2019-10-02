using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.MasterContext {

    public partial class GetMUserResult {
        private string _wUsrIdCName;

        [DataMember]
        public string wUsrIdCName {
            get {
                return _wUsrIdCName;
            }
            set { _wUsrIdCName = wUsrId + " " + wCName; }
        }
    }
}