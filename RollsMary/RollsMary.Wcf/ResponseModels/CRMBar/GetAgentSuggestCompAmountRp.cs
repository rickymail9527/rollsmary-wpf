using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CRMBar {
    [DataContract]
    public class GetAgentSuggestCompAmountRp : BaseRp {

        [DataMember]
        public decimal? CompAmount { get; set; }

        [DataMember]
        public decimal? ThisMthCompAmount { get; set; }
    }
}