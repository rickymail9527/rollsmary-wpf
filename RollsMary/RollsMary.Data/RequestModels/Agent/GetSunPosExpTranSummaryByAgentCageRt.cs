using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetSunPosExpTranSummaryByAgentCageRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pAgentCodeIn_Auth { get; set; }

        [DataMember]
        public string pExpType { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}
