using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V4 {
    public class CheckAgentSiteLoginRp {
        [JsonProperty(PropertyName = "outputUserTypeCd")]
        public string OutputUserTypeCd { get; set; }
    }
}