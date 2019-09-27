using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.Agent;

namespace RollsMary.WebAPI.SUN.Models.ApiAgent
{
    [Validator(typeof(GetAgentDocumentListRtValidator))]
    public class GetAgentDocumentListRt
    {
        [JsonProperty("agentRowID")]
        public long AgentRowID { get; set; }
        [JsonProperty("typeList")]
        public string[] TypeList { get; set; }
        [JsonProperty("page")]
        public int Page { get; set; }
        [JsonProperty("pageSize")]
        public int PageSize { get; set; }
    }
}