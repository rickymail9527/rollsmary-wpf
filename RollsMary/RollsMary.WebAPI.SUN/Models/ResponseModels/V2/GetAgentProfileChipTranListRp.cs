using Newtonsoft.Json;
using System.Collections.Generic;


namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    public class GetAgentProfileChipTranListRp : ResponseBaseModel {
        private List<GetAgentProfileChipTranListDataModel> _data = new List<GetAgentProfileChipTranListDataModel>();
        [JsonProperty(PropertyName = "data")]
        public List<GetAgentProfileChipTranListDataModel> Data {
            get { return _data; }
            set { _data = value; }
        }

    }
    public class GetAgentProfileChipTranListDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "agentCode")]
        public string AgentCode { get; set; }
        [JsonProperty(PropertyName = "agentCName")]
        public string AgentCName { get; set; }
        [JsonProperty(PropertyName = "totalAmount")]
        public decimal TotalAmount { get; set; }
        private List<ChipCodeListDataModel> _chipCodeList = new List<ChipCodeListDataModel>();
        [JsonProperty(PropertyName = "chipCodeList")]
        public List<ChipCodeListDataModel> ChipCodeList {
            get { return _chipCodeList; }
            set { _chipCodeList = value; }
        }
    }

    public class ChipCodeListDataModel {
        [JsonProperty(PropertyName = "chipCode")]
        public string ChipCode { get; set; }
        [JsonProperty(PropertyName = "amount")]
        public decimal Amount { get; set; }
    }

}