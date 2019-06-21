using Newtonsoft.Json;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class GetUserInfoByActionCodeRt {
        [JsonProperty(PropertyName = "actionCd")]
        public string pActionCode { get; set; }
    }
}