using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.General;

namespace RollsMary.WebAPI.SUN.Models.ApiGeneral {
    [Validator(typeof(GetAgentDocumentListRtValidator))]
    public class GetAgentDocumentListRt : GetDocumentListRt {
        [JsonProperty("agentRowID")]
        public long AgentRowID { get; set; }

        public GetAgentDocumentListRt() {
            DocType = OptionListKey.DOC_TYPE_AGENTMD;
        }
    }
}