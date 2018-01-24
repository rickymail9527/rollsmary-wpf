using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetCRMMarketingAgentSummaryRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIns { get; set; }
    }
}