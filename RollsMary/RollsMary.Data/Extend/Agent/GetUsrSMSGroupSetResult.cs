using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.AgentContext {

    public partial class GetUsrSMSGroupSetResult {
        private string _RecordState = "N";

        [DataMember]
        public string RecordState {
            get { return _RecordState ?? "N"; }
            set { _RecordState = value; }
        }


        private char _wIsEnableAgentUpd = 'A';
        [DataMember]
        public char wIsEnableAgentUpd {
            get { return (wSMSGrp == "SMS_GRP_AGENTUPD" && wStatus == 'A' && (wOutputType == "SMS_UO" || wOutputType == "APP_UO")) ? 'T' : 'A'; }
            set { _wIsEnableAgentUpd = value; }
        }


        private char _wIsEnable = 'T';
        [DataMember]
        public char wIsEnable {
            get { return _wIsEnable; }
            set { _wIsEnable = value; }
        }
    }
}
