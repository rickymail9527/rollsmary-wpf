using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetAgentIdentityRt : BaseRt {
        [DataMember]
        public string pAgentCode { get; set; }


    }

}
