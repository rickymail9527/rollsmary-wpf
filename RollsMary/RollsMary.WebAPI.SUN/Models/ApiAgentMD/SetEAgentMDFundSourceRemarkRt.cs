using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    [JsonObject]
    public class SetEAgentMDFundSourceRemarkRt : SetEAgentMDInfoBase
    {
        [JsonProperty("fundSourceRemark")]
        public string wFundSourceRemark { get; set; }
    }
}