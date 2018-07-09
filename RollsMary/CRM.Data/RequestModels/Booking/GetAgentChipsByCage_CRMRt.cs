using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetAgentChipsByCage_CRMRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public long? pUserRid { get; set; }
    }
}
