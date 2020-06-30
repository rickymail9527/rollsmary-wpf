using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.AgentMD;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD {
    [JsonObject]
    [Validator(typeof(GetEAgentMDTelRtValidator))]
    public class GetEAgentMDTelListRt {
        [JsonProperty("refRID")]
        public long RefRID { get; set; }
        [JsonProperty("userID")]
        public long UserID { get; set; }
        [JsonProperty("recType")]
        public string RecType { get; set; }
    }
}