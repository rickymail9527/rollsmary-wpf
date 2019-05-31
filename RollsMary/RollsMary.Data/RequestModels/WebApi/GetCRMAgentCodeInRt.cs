using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetCRMAgentCodeInRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}