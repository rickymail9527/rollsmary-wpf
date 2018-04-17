using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    public class GetAgentFollowDtl_SMS_WELCOME_LVL4TO9Rt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
