using System.Runtime.Serialization;
// 8.6   Get Sub Agent Rolling By Months(下線管理 – 下線戶口資料 – 最近3個月轉碼)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_AgentRollingByMonthRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public int show_months { get; set; }
        [DataMember]
        public string currency_code { get; set; }
        
    }

}
