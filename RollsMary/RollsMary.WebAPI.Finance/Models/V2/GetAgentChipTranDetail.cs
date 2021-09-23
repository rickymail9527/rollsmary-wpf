using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAgentChipTranDetailRt : BaseRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        [JsonProperty(PropertyName = "chipType")]
        public string pChipType { get; set; }
    }

    public class GetAgentChipTranDetailRp {
        private List<AgentChipTranDetailModel> _Lst = new List<AgentChipTranDetailModel>();

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentCName { get; set; }

        [JsonProperty(PropertyName = "totBal")]
        public decimal TotalBalance { get; set; }

        [JsonProperty(PropertyName = "dataList")]
        public List<AgentChipTranDetailModel> Lst { get { return _Lst; } set { _Lst = value; } }

    }
    public class AgentChipTranDetailModel {
        [JsonProperty(PropertyName = "crtTimestamp")]
        public DateTime? CurDateTime { get; set; }

        [JsonProperty(PropertyName = "tranType")]
        public string TranType { get; set; }

        [JsonProperty(PropertyName = "custCName")]
        public string CustCName { get; set; }

        [JsonProperty(PropertyName = "storeType")]
        public string StoreType { get; set; }

        [JsonProperty(PropertyName = "cashChipAmt")]
        public decimal CashChipAmt { get; set; }

        [JsonProperty(PropertyName = "Bal")]
        public decimal Balance { get; set; }

        [JsonProperty(PropertyName = "compCName")]
        public string CompCName { get; set; }
        [JsonProperty(PropertyName = "updByCName")]
        public string UpdByCName { get; set; }
        [JsonProperty(PropertyName = "remark")]
        public string Remark { get; set; }

    }
}
