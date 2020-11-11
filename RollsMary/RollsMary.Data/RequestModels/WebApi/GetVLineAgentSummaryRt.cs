using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetVLineAgentSummaryRt : BaseListRt {

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pSubAgentCode { get; set; }

        [DataMember]
        public string pYearMonth { get; set; }
    }
}