using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetCustomerMemberClubRt : BaseRt {
        [DataMember]
        public long RowID { get; set; }
        [DataMember]
        public long wMemberClubRID { get; set; }
        [DataMember]
        public string wAgentCodeIn { get; set; }
        [DataMember]
        public long wCustomerRID { get; set; }
        [DataMember]
        public string wMemberClubID { get; set; }
    }
}
