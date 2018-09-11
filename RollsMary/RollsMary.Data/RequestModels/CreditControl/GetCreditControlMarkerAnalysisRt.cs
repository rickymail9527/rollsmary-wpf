using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControlMarkerAnalysisRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}