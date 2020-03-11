using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetSettlementCurrListRt : BaseListRt {

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public string pSettlePeriod { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}