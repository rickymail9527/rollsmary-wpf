using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {

    [DataContract]
    public class GetAgentAuthList_ByAgentCodeRt : BaseListRt {

        [DataMember]
        public string pAgentCode { get; set; }
    }
}