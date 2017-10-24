using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {
    [DataContract]
    public class GetAgentFollowUpTeamMemberListRp : BaseListRp {
        [DataMember]
        public List<GetAgentFollowUpTeamMemberListResult> wLst { get; set; }
    }
}