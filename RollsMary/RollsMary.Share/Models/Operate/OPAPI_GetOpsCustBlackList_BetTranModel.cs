using System.Runtime.Serialization;

namespace RollsMary.Share.Models {
    [DataContract]
    public class OPAPI_GetOpsCustBlackList_BetTranModel {
        [DataMember]
        public string wAgentCodeIn { get; set; }

        [DataMember]
        public long wCustomerRID { get; set; }

        [DataMember]
        public string IsFromParam { get; set; }
    }
}
