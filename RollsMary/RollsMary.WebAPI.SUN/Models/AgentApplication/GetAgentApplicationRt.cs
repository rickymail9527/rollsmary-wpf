using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;

namespace RollsMary.WebAPI.SUN.Models.AgentApplication {
    [JsonObject]
    [Validator(typeof(GetAgentApplicationRtValidator))]
    public class GetAgentApplicationRt {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("userID")]
        public long UserID { get; set; }
    }
}