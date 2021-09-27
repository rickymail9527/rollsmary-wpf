using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControlAgentContactHistoryV2Rt : BaseListRt {

        [DataMember]
        public char pIncludeSubsidiary { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char pIsAll { get; set; }
    }
}