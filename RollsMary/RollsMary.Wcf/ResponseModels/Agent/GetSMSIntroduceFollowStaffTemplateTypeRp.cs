using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetSMSIntroduceFollowStaffTemplateTypeRp : BaseListRp {
        [DataMember]
        public List<GetSMSIntroduceFollowStaffTemplateTypeResult> wLst { get; set; }
    }
}