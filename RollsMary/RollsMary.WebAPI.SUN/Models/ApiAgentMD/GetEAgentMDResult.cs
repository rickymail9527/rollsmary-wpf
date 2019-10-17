

using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    public class GetEAgentMDResult
    {
        [JsonProperty("rowID")]
        public long RowID{ get; set; }
        [JsonProperty("agentCodeIn")]
        public string wAgentCodeIn{ get; set; }
        [JsonProperty("updBy")]
        public long wUpdBy{ get; set; }
        [JsonProperty("idNo")]
        public string wIDNo{ get; set; }
    }
}