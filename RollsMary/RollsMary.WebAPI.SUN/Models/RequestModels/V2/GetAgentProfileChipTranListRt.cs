using Newtonsoft.Json;


namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    ///18.1 Get Agent Chip Tran  存款結賒
    /// </summary>
    public class GetAgentChipTranListRt {
        [JsonProperty(PropertyName = "lvlAgentCodeIn")]
        public string LvlAgentCodeIn { get; set; }
    }
}