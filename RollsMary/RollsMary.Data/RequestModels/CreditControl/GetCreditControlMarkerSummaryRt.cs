using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControlMarkerSummaryRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pReturnType { get; set; }

    }
}