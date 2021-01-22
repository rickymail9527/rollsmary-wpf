using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {

    [DataContract]
    public class GetAgentAuthList_AgentCode_ShareRt : BaseListRt {

        [DataMember]
        public string pAgentCode { get; set; }
    }
}