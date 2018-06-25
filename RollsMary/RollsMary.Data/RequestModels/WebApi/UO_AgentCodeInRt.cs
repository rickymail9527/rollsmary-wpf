using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class UO_AgentCodeInRt {
        [DataMember]
        public string agent_codein { get; set; }        
    }

}