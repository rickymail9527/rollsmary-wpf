using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 18.8  取得APP Setting(股東是否可在APP進行修改)
    /// </summary>
    public class GetAgentProfileSettingRt {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }
    }
}