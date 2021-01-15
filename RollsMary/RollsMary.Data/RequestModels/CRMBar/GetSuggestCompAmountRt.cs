using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CRMBar {
    public class GetSuggestCompAmountRt {
        [DataMember]
        public string AgentCodeIn { get; set; }

        [DataMember]
        public string YearMth { get; set; }
    }
}
