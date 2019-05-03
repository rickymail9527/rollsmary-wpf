using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetEliUoEliteRollingSummaryRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pEliteCodeIn { get; set; }

        [DataMember]
        public string pYearMth { get; set; }
    }
}