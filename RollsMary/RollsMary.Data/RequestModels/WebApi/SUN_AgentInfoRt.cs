using System.Runtime.Serialization;
// 8.1   Get Sub Agent By Create Date (下線管理列表-依開戶日期)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentInfoRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string agent_name { get; set; }
    }

}
