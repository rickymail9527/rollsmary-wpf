using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class GetAgentAuthList_ByAgentCodeInForPassengerRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string @pwType { get; set; }

        [DataMember]
        public char @pwStatus { get; set; }
    }
}
