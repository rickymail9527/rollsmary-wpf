using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetMthEndFxRateRt : BaseListRt {

        [DataMember]
        public string pLocationGrp { get; set; }

        [DataMember]
        public string pSettlePeriod { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char pGenRec { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }
    }
}