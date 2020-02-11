using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetCustomerMemberClub_CompanyRt : BaseRt {
        [DataMember]
        public long pCustomerRID { get; set; }
        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
