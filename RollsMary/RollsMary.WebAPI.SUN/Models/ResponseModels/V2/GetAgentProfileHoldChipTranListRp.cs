using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    ///18.7.1 Get Agent Profile Hold Chip Tran 凍結下線存款
    /// </summary>
    public class GetAgentProfileHoldChipTranListRp : ResponseBaseModel {
        private List<GetAgentProfileHoldChipTranListDataModel> _data = new List<GetAgentProfileHoldChipTranListDataModel>();
        [JsonProperty(PropertyName = "data")]
        public List<GetAgentProfileHoldChipTranListDataModel> Data { get { return _data; } set { _data = value; } }
    }

    public class GetAgentProfileHoldChipTranListDataModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string AgentCodeDisplay { get; set; }

        [JsonProperty(PropertyName = "requestRefNo")]
        public string RequestRefNo { get; set; }

        [JsonProperty(PropertyName = "holdType")]
        public string HoldType { get; set; }

        [JsonProperty(PropertyName = "expiryType")]
        public string ExpiryType { get; set; }

        [JsonProperty(PropertyName = "expiryDate")]
        public DateTime ExpiryDate { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "holdChipAmt")]
        public decimal HoldChipAmt { get; set; }

        [JsonProperty(PropertyName = "confirmUser")]
        public string ConfirmUserCName { get; set; }

        [JsonProperty(PropertyName = "confirmComp")]
        public string ConfirmCompCName { get; set; }

        [JsonProperty(PropertyName = "holdStatus")]
        public char HoldStatus { get; set; }

        [JsonProperty(PropertyName = "crtTimestamp")]
        public DateTime CrtTimestamp { get; set; }

        [JsonProperty(PropertyName = "updDt")]
        public DateTime UpdDt { get; set; }

    }
}