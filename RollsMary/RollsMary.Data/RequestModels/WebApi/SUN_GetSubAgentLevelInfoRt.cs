using System.Runtime.Serialization;
// 7.5   Get Sub Agent Level Info (下線列表)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_GetSubAgentLevelInfoRt {
        [DataMember]
        public string agent_codein { get; set; }        
    }

}
