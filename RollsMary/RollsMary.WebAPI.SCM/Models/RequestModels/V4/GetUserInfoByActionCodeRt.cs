using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V4 {
    public class GetUserInfoByActionCodeRt {
        [JsonProperty(PropertyName = "actionCd")]
        public string pActionCode { get; set; }
    }
}