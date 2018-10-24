using System.Runtime.Serialization;
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentCodeInRt {
        [DataMember]
        public string agent_codein { get; set; }        
    }

}