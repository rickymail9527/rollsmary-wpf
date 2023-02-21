using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {

    [DataContract]
    public class GetAgentAuthTelByCodeInRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
