using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetAgentSummaryCredit_IOUPenalty_V2Rt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char pIsUpAgent { get; set; }

        [DataMember]
        public string pMType { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }
    }
}
