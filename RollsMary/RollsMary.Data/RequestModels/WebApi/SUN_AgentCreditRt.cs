using System.Runtime.Serialization;
// 8.5   Get Sub Agent Credit (下線管理 – 下線戶口資料 – 批額資料)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentCreditRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string currency_code { get; set; }
    }

}
