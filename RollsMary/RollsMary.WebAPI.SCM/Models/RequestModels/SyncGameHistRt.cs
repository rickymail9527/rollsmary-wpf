using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.SCM.Models.RequestModels {
    public class SyncGameHistRt {
        [JsonProperty(PropertyName = "action")]
        public string pAction { get; set; }

        [JsonProperty(PropertyName = "zoneCode")]
        public string pZoneCode { get; set; }

        [JsonProperty(PropertyName = "admissionID")]
        public long pAdmissionID { get; set; }

        [JsonProperty(PropertyName = "tranType")]
        public string pTranType { get; set; }

        [JsonProperty(PropertyName = "tranDateTime")]
        public DateTime pTranDateTime { get; set; }

        [JsonProperty(PropertyName = "betAmt")]
        public decimal pBetAmt { get; set; }

        [JsonProperty(PropertyName = "betResult")]
        public string pBetResult { get; set; }



        [JsonProperty(PropertyName = "cashChipAmt")]
        public decimal pCashChipAmt { get; set; }

        [JsonProperty(PropertyName = "cashChipBFBalanceAmt")]
        public decimal pCashChipBalBfAmt { get; set; }

        [JsonProperty(PropertyName = "cashChipBalanceAmt")]
        public decimal pCashChipBalAmt { get; set; }

        [JsonProperty(PropertyName = "NNChipAmt")]
        public decimal pNNChipAmt { get; set; }

        [JsonProperty(PropertyName = "NNChipBFBalanceAmt")]
        public decimal pNNChipBalBfAmt { get; set; }

        [JsonProperty(PropertyName = "NNChipBalanceAmt")]
        public decimal pNNChipBalAmt { get; set; }




        [JsonProperty(PropertyName = "importRID")]
        public long pImportRID { get; set; }

        [JsonProperty(PropertyName = "latestFundInRID")]
        public long pFundInRID { get; set; }

        [JsonProperty(PropertyName = "hasSeat")]
        public char pHasSeat { get; set; }
    }
}