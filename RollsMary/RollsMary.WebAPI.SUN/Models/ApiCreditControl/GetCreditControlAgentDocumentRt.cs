using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.CreditControl;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditControl {
    [JsonObject]
    [Validator(typeof(GetCreditControlAgentDocumentRtValidator))]
    public class GetCreditControlAgentDocumentRt {
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty("includeSubsidiary")]
        public bool IncludeSubsidiary { get; set; }
        [JsonProperty("status")]
        public char? Status { get; set; }
        [JsonProperty("sizeType")]
        public char SizeType { get; set; }
        [JsonProperty("page")]
        public int Page { get; set; }
        [JsonProperty("pageSize")]
        public int PageSize { get; set; }
    }
}