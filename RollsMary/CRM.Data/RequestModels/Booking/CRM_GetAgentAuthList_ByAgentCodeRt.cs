using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class CRM_GetAgentAuthList_ByAgentCodeRt : BaseListRt {
        [DataMember]
        public string pAgentCode { get; set; }
    }
}
