using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.RequestModels.V2 {
    /// <summary>
    ///18.1.1 Get Agent Chip Tran Dtl 存款結賒Details
    /// </summary>
    public class GetAgentProfileChipTranDtlRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "chipCode")]
        public string ChipCode { get; set; }
        [JsonProperty(PropertyName = "totalAmount")]
        public decimal TotalAmount { get; set; }

    }
}