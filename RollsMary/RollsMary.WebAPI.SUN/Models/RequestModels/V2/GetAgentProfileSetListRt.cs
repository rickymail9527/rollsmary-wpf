using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    /// 5. Get Agent Profile Set List 下線戶口設定列表
    /// </summary>
    public class GetAgentProfileSetListRt {
        [JsonProperty(PropertyName = "lvlAgentCodeIn")]
        public string LvlAgentCodeIn { get; set; }
    }
}