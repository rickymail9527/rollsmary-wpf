using System.Collections.Generic;

namespace RollsMary.Marketing.MarketingService {
    public partial class GetMDAgentFollowMovementDtlResult {

        public string wCheckingStatus { get; set; }
        public string wCheckingRemark { get; set; }


        public long? wNewTeamRid_org { get; set; }
        public long? wNewUsrRid_org { get; set; }
        public long? wNewIsMainInCharge_org { get; set; }

        public int wIndex_z { get; set; }

        private List<GetTeamMemberList_MarketingResult> _TeamMemberLst;
        public List<GetTeamMemberList_MarketingResult> TeamMemberLst {
            get { return _TeamMemberLst; }
            set {
                _TeamMemberLst = value;
                RaisePropertyChanged("TeamMemberLst");
            }
        }
    }
}
