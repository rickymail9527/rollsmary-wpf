using Newtonsoft.Json;
namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    ///18.11 Get AgentList By UpLvlAgentCodeIn 取得下線戶口List
    /// </summary>
    public class GetAgentListByUpLvlAgentCodeInRt {
        [JsonProperty(PropertyName = "lvlAgentCodeIn")]
        public string LvlAgentCodeIn { get; set; }
    }
}