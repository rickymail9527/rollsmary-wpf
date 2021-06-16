using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiGeneral
{
    [Validator(typeof(GetOptionListByAgentCodeInRtValidator))]
    public class GetOptionListByAgentCodeInRt
    {
        [JsonProperty("keys")]
        public List<OptionListKey> Keys { get; set; }
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
    }
}