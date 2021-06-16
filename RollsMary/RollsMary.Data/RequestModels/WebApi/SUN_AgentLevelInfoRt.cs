using System.Runtime.Serialization;
// 8.3.1   Get Sub Agent Level Info (上線列表)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentLevelInfoRt {
        [DataMember]
        public string agent_codein { get; set; }        
    }

}
