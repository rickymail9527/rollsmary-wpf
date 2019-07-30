using Newtonsoft.Json;
namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 18.6.3 Get Agent Profile DownConditionSet    下線獨立戶口設置 （下線戶口設定）
    /// </summary>
    public class GetAgentProfileDownConditionSetRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        //[JsonProperty(PropertyName = "profileTranType")]
        //public string ProfileTranType { get; set; }
    }
}