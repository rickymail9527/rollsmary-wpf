using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetVLineAgentListRt : BaseListRt {

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pShowDtl { get; set; }
    }
}