using Newtonsoft.Json;
namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 18.6.4 Get Agent Profile CreditSet  List 下線獨立戶口設置 （批額設定）
    /// </summary>
    public class GetAgentProfileCreditSetListRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }
    }
}