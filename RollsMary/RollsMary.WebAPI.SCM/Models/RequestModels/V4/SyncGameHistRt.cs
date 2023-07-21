using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V4 {
    public class SyncGameHistRt {
        [JsonProperty(PropertyName = "dataList")]
        public List<SyncGameHistDataModel> pDataList { get; set; }
    }

    public class SyncGameHistDataModel {
        [JsonProperty(PropertyName = "action")]
        public string Action { get; set; }

        [JsonProperty(PropertyName = "zoneCd")]
        public string ZoneCd { get; set; }

        [JsonProperty(PropertyName = "admissionId")]
        public long AdmissionID { get; set; }

        [JsonProperty(PropertyName = "tranTypeCd")]
        public string TranTypeCd { get; set; }
        //2023-07-21 Osborn add, 雙錢包需要傳輸的遊戲類型, 如 BA、NN
        [JsonProperty(PropertyName ="gameTypeCd")]
        public string GameTypeCd { get; set; }

        [JsonProperty(PropertyName = "tranDateTime")]
        public DateTime TranDateTime { get; set; }

        [JsonProperty(PropertyName = "betAmt")]
        public decimal BetAmt { get; set; }

        [JsonProperty(PropertyName = "betResult")]
        public string BetResult { get; set; }



        [JsonProperty(PropertyName = "cashChipAmt")]
        public decimal CashChipAmt { get; set; }

        [JsonProperty(PropertyName = "NNChipAmt")]
        public decimal NNChipAmt { get; set; }

        [JsonProperty(PropertyName = "switchZoneCount")]
        public int SwitchZoneCount { get; set; }


        [JsonProperty(PropertyName = "importRid")]
        public long ImportRID { get; set; }

        [JsonProperty(PropertyName = "latestFundInRid")]
        public long FundInRID { get; set; }

        [JsonProperty(PropertyName = "hasSeat")]
        public char HasSeat { get; set; }

        [JsonProperty(PropertyName = "updBy")]
        public long UpdBy { get; set; }
    }
}