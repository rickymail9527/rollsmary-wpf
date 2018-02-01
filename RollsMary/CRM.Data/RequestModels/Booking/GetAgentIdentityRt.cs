using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetAgentIdentityRt : BaseListRt {
        [DataMember]
        public string pAgentCode { get; set; }


    }

}
