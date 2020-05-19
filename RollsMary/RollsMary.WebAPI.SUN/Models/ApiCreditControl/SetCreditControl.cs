using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Validator.CreditControl;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditControl {
    [JsonObject]
    [Validator(typeof(SetCreditControlValidator))]
    public class SetCreditControl {
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty("remark")]
        public string Remark { get; set; }
        [JsonProperty("summary")]
        public string Summary { get; set; }
        [JsonProperty("recStatus")]
        public char RecStatus { get; set; }
        [JsonProperty("recordState")]
        public RecordStatus RecordState { get; set; }
    }
}