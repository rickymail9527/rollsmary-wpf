using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class CRM_GetAgentAuthList_ByAgentCode_ShareRt : BaseListRt {
        [DataMember]
        public string pAgentCode { get; set; }
    }
}
