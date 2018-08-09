using System.Runtime.Serialization;
// 8.2   Get Sub Agent Latest (下線管理列表-依類型)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentInfoByTypeRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string currency_code { get; set; }
        [DataMember]
        public string show_type { get; set; }
        [DataMember]
        public string agent_name { get; set; }
    }

}
