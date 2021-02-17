

using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {
    public class GetRollingCentreAgentIOURt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char pRateType { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }





    }
}

