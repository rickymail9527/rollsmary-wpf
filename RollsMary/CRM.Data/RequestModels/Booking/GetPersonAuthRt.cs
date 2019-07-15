using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetPersonAuthRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pCName { get; set; }

        [DataMember]
        public string pRole { get; set; }

        [DataMember]
        public char? pStatus { get; set; }
    }
}
