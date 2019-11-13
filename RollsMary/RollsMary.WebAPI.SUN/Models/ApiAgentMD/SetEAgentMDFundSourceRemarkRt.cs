using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD {
    [JsonObject]
    public class SetEAgentMDFundSourceRemarkRt : SetEAgentMDInfoBase {
        [JsonProperty("fundSourceRemark")]
        public string FundSourceRemark { get; set; }
    }
}