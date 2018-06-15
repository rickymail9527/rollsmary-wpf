using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SCM.DataContext {
    public partial class GetUsrSMSTel_ByUser_WebApiResult {
        private string _RecordState = "N";

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }
    }
}