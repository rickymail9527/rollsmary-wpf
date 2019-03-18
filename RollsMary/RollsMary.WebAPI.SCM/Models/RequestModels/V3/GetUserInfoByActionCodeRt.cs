using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class GetUserInfoByActionCodeRt {
        [JsonProperty(PropertyName = "actionCd")]
        public string pActionCode { get; set; }
    }
}