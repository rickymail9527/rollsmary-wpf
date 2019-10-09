

using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD {
    public class GetEAgentMDResult {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty("updBy")]
        public long UpdBy { get; set; }
        [JsonProperty("idNo")]
        public string IDNo { get; set; }
    }
}