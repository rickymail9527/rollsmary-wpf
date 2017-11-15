using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class GetAgentQRCodeRt {

        [DataMember]
        public string agent_codein { get; set; }

    }
}
