using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {

    [DataContract]
    public class GetAgentAuthList_ByAgentCodeInForPassenger_ShareRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string @pwType { get; set; }

        [DataMember]
        public char @pwStatus { get; set; }
    }
}
