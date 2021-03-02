using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    ///18.7.1 Get Agent Profile Hold Chip Tran 凍結下線存款
    /// </summary>
    public class GetAgentProfileHoldChipTranListRt {
        [JsonProperty(PropertyName = "lvlAgentCodeIn")]
        public string LvlAgentCodeIn { get; set; }
    }
}