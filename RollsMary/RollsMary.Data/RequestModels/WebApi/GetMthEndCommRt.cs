using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    public class GetMthEndCommRt : BaseListRt {
        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public string pYearMth { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pAgentCode { get; set; }
        [DataMember]
        public string pLocationGrp { get; set; }

    }
}
