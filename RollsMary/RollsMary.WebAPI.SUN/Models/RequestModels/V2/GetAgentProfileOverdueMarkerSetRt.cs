using Newtonsoft.Json;
namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 18.2.1 Get Agent Profile OverdueMarkerSet  下線過期出碼通知
    /// </summary>
    public class GetAgentProfileOverdueMarkerSetRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }
    }
}
