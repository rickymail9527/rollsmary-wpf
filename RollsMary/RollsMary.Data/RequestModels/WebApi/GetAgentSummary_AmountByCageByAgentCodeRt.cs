using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetAgentSummary_AmountByCageByAgentCodeRt : BaseListRt {

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pShowPlaceInfo { get; set; }
    }
}