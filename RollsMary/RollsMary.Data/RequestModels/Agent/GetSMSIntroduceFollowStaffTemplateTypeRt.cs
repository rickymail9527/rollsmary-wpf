using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    public class GetSMSIntroduceFollowStaffTemplateTypeRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
