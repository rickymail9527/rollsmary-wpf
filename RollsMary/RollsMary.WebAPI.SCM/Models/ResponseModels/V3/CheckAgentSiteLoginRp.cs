using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V3 {
    public class CheckAgentSiteLoginRp {
        [JsonProperty(PropertyName = "outputUserTypeCd")]
        public string OutputUserTypeCd { get; set; }
    }
}