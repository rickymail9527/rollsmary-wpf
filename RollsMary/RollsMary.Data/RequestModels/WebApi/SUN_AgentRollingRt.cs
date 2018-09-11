using System.Runtime.Serialization;
// 9.2   Get Sub Agent Rolling (下線管理 - 下線轉碼)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentRollingRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string currency_code { get; set; }
        [DataMember]
        public string include_under { get; set; }
    }

}
