using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetMAgentByAgentCodeRt : BaseListRt {

        [DataMember]
        public string pAgentCode { get; set; }
    }
}