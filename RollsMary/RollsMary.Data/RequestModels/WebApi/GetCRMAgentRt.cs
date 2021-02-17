using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetCRMAgentRt : BaseListRt {

        [DataMember]
        public string pShowAuthorize { get; set; }

        [DataMember]
        public string pAgentCode { get; set; }
    }
}