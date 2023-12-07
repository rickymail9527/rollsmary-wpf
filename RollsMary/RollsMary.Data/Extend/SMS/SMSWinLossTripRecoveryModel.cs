using RollsMary.Data.DataContext.SMSContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.Extend.SMS {
    [DataContract]
    public class SMSWinLossTripRecoveryModel : SMSRecoveryBaseModel {

        [DataMember]
        public List<GetSMSCustWinLossTripResult> CustWinLossTripLst { get; set; }

        [DataMember]
        public List<GetSMSAgentAuth_BOSSResult> SMSAgentAuthBoss { get; set; }

        [DataMember]
        public List<GetSMSExpCategoryTripResult> ExpCategoryTripLst { get; set; }

        [DataMember]
        public List<GetSMSMDContactNotesTripResult> MDContactNotesTripLst { get; set; }

        [DataMember]
        public List<GetSMSCustWinLossRemarkResult> CustWinLossRemarkLst { get; set; }

        [DataMember]
        public List<GetSMSAgentFollowResult> SMSAgentFollow { get; set; }
    }
}
