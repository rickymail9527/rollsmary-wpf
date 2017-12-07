using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.ReportContext {
    public partial class GetRptMDAgentFollowMovementDtlResult {
        private string _wIsMainInCharge_org_Title;

        [DataMember]
        public string wIsMainInCharge_org_Title {
            get { return _wIsMainInCharge_org_Title; }
            set { _wIsMainInCharge_org_Title = value; }
        }

        private string _wAction_Title;

        [DataMember]
        public string wAction_Title {
            get { return _wAction_Title; }
            set { _wAction_Title = value; }
        }

        private string _wIsMainInCharge_Title;

        [DataMember]
        public string wIsMainInCharge_Title {
            get { return _wIsMainInCharge_Title; }
            set { _wIsMainInCharge_Title = value; }
        }
    }
}
