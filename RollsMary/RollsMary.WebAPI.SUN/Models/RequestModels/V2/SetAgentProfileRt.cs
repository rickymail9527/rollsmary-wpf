using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 2. Set Agent Profile 個人化設定(貸款到期前通知)
    /// </summary>
    public class SetAgentProfileRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "notifyBeforeDueDate")]
        public int NotifyBeforeDueDate { get; set; }
    }
}