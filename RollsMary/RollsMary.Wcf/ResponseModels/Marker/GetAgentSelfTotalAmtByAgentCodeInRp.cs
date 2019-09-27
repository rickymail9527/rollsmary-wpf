using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetAgentSelfTotalAmtByAgentCodeInRp : BaseRp {
        [DataMember]
        public decimal wAgentSelfTotalAmount { get; set; }
    }
}