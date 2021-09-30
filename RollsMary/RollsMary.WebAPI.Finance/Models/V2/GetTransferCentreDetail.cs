using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetTransferCentreDetailRt : BaseRt {

        [JsonProperty(PropertyName = "rowId")]
        public string pRowId { get; set; }

    }

    public class GetTransferCentreDetailRp {

        [JsonProperty(PropertyName = "crtTimestamp")]
        public System.DateTime TransferDt { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "totAmt")]
        public decimal TotalAmount { get; set; }

        //[JsonProperty(PropertyName = "agentCode")]
        //public string wFromAgentCode { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wFromAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string wFromAgentCName { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string wFromAgentCodeDisplay { get; set; }

        //[JsonProperty(PropertyName = "agentLoginId")]
        //public string wFromAgentCode_Old { get; set; }

        //[JsonProperty(PropertyName = "location")]
        //public string wFromLocation { get; set; }


        private List<GetTransferCentreDetailModel> _Lst = new List<GetTransferCentreDetailModel>();
        [JsonProperty(PropertyName = "dataList")]
        public List<GetTransferCentreDetailModel> Lst { get { return _Lst; } set { _Lst = value; } }


    }

    public class GetTransferCentreDetailModel {
        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "amt")]
        public decimal Amount { get; set; }

        //[JsonProperty(PropertyName = "agentCode")]
        //public string wAgentCode { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string wCName { get; set; }

        [JsonProperty(PropertyName = "agentLoginId")]
        public string wAgentCode_Old { get; set; }

        [JsonProperty(PropertyName = "location")]
        public string wToLocation { get; set; }
    }

}