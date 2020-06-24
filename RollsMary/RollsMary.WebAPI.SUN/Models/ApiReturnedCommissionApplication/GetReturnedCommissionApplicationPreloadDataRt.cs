using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.ReturnedCommissionApplication;

namespace RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication {
    [JsonObject]
    [Validator(typeof(GetReturnedCommissionApplicationPreloadDataRtValidator))]
    public class GetReturnedCommissionApplicationPreloadDataRt {
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
    }
}