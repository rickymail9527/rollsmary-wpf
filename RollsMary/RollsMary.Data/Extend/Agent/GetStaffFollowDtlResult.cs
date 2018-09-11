using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.AgentContext {
    public partial class GetStaffFollowDtlResult {
        private string _RecordState = "N";
        private bool _wIsNewCommEnabled = false;

        [DataMember]
        public string RecordState {
            get { return _RecordState; }
            set { _RecordState = value; }
        }

        private long _TakeOverUsrRid = 0;

        [DataMember]
        public long wTakeOverUsrRid {
            get { return _TakeOverUsrRid; }
            set { _TakeOverUsrRid = value; }
        }

        private string _TakeOverCName = "";

        [DataMember]
        public string wTakeOverCName {
            get { return _TakeOverCName; }
            set { _TakeOverCName = value; }
        }

        [DataMember]
        public int wIsSelect { get; set; }

        [DataMember]
        public bool wIsNewCommEnabled {
            get { return _wIsNewCommEnabled; }
            set { _wIsNewCommEnabled = value; }
        }


    }
}
