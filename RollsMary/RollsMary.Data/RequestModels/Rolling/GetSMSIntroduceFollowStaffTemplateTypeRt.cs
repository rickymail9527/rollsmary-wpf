using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {
    public class GetSMSIntroduceFollowStaffTemplateTypeRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
