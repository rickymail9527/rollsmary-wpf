using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ResponseModels.V2 {
    /// <summary>
    ///18.1.1 Get Agent Chip Tran Dtl 存款結賒Details
    /// </summary>
    public class GetAgentChipTranDtlRp : ResponseBaseModel {
        private List<GetAgentChipTranDtlDataModel> _data = new List<GetAgentChipTranDtlDataModel>();
        [JsonProperty(PropertyName = "data")]
        public List<GetAgentChipTranDtlDataModel> Data {
            get { return _data; }
            set { _data = value; }
        }
    }

    public class GetAgentChipTranDtlDataModel {
        [JsonProperty(PropertyName = "agentCName")]
        public string AgentCName { get; set; }
        [JsonProperty(PropertyName = "depositorCName")]
        public string DepositorCName { get; set; }

        [JsonProperty(PropertyName = "curDateTime")]
        public DateTime CurDateTime { get; set; }

        [JsonProperty(PropertyName = "tranType")]
        public string TranType { get; set; }

        [JsonProperty(PropertyName = "storeType")]
        public string StoreType { get; set; }


        [JsonProperty(PropertyName = "cashChip")]
        public decimal CashChip { get; set; }
        [JsonProperty(PropertyName = "balance")]
        public decimal Balance { get; set; }

        [JsonProperty(PropertyName = "updByCName")]
        public string UpdByCName { get; set; }

        [JsonProperty(PropertyName = "compCName")]
        public string CompCName { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string Remark { get; set; }


    }
}