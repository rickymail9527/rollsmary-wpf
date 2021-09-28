using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;

namespace RollsMary.WebAPI.SUN.Models.AgentApplication {
    [Validator(typeof(SetAgentApplicationCancelledRtValidator))]
    public class SetAgentApplicationCancelledRt {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("updBy")]
        public long UpdBy { get; set; }
    }
}