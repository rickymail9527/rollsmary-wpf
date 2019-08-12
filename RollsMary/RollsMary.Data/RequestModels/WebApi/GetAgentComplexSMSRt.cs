using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class GetAgentComplexSMSRt {        
        [DataMember]
        public string token { get; set; }
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string daterange { get; set; }
    }
}