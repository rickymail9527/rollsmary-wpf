using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Validator.General;

namespace RollsMary.WebAPI.SUN.Models.ApiGeneral {
    [Validator(typeof(SetAgentDocumentsRtValidator))]
    public class SetAgentDocumentsRt : SetDocumentsRt {
        [JsonProperty("agentRowID")]
        public long AgentRowID { get; set; }
        public SetAgentDocumentsRt() {
            DocType = OptionListKey.DOC_TYPE_AGENTMD;
        }
    }
}