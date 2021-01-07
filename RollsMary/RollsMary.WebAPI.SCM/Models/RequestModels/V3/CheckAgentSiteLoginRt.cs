using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class CheckAgentSiteLoginRt {
        [JsonProperty(PropertyName = "loginId")]
        public string LoginID { get; set; }
    }
}