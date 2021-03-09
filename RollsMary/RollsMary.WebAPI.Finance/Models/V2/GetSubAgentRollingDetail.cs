using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetSubAgentRollingDetailRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string pType { get; set; }

        [JsonProperty(PropertyName = "includeDown")]
        public string pIncludeDown { get; set; }

    }

    public class GetSubAgentRollingDetailRp {
        private List<SubAgentRollingDetailModel> _DataLst = new List<SubAgentRollingDetailModel>();

        [JsonProperty(PropertyName = "totRolling")]
        public decimal TotalRolling { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<SubAgentRollingDetailModel> DataLst { get { return _DataLst; } set { _DataLst = value; } }
    }

    public class SubAgentRollingDetailModel {

        [JsonProperty(PropertyName = "type")]
        public string Type { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string AgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "checkInDateTime")]
        public DateTime? CheckInDateTime { get; set; }

        [JsonProperty(PropertyName = "checkOutDateTime")]
        public DateTime? CheckOutDateTime { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "rolling")]
        public decimal Rolling { get; set; }

        [JsonProperty(PropertyName = "winLoss")]
        public decimal WinLoss { get; set; }

        [JsonProperty(PropertyName = "custCName")]
        public string CustCName { get; set; }
    }

}