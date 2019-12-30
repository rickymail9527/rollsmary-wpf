using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiSUN.RequestModels {
    public class GetAgentByAgentCode_UserControlRt
    {
        [JsonProperty("lineGrp")]
        public string LineGrp { get; set; }
        [JsonProperty("agentCode")]
        public string AgentCode { get; set; }
        [JsonProperty("compNo")]
        public int CompNo { get; set; }
        [JsonProperty("userRid")]
        public long UserRID { get; set; }
        [JsonProperty("location")]
        public string Location { get; set; }
    }
}