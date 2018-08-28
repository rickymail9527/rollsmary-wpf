using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.RequestModels {
    public class EasyBetGameHistRt {
        [JsonProperty(PropertyName = "dataList")]
        public List<GetEasyBetGameHistDataModel> pDataList { get; set; }

    }

    public class GetEasyBetGameHistDataModel {
        [JsonProperty(PropertyName = "wZoneCD")]
        public string wZoneCD { get; set; }

        [JsonProperty(PropertyName = "wSessionID")]
        public long wSessionID { get; set; }

        [JsonProperty(PropertyName = "wTranType")]
        public string wTranType { get; set; }

        [JsonProperty(PropertyName = "wTranDateTime")]
        public DateTime wTranDateTime { get; set; }

        [JsonProperty(PropertyName = "wBetAmt")]
        public decimal wBetAmt { get; set; }

        [JsonProperty(PropertyName = "wBetResult")]
        public string wBetResult { get; set; }

        [JsonProperty(PropertyName = "wWinlossAmt")]
        public decimal wWinlossAmt { get; set; }

        [JsonProperty(PropertyName = "wTranAmt")]
        public decimal wTranAmt { get; set; }

        [JsonProperty(PropertyName = "wBalBfAmt")]
        public decimal wBalBfAmt { get; set; }

        [JsonProperty(PropertyName = "wBalAmt")]
        public decimal wBalAmt { get; set; }

        [JsonProperty(PropertyName = "wNRefTranAmt")]
        public decimal wNRefTranAmt { get; set; }

        [JsonProperty(PropertyName = "wNRefBalBfAmt")]
        public decimal wNRefBalBfAmt { get; set; }

        [JsonProperty(PropertyName = "wNRefBalAmt")]
        public decimal wNRefBalAmt { get; set; }

        [JsonProperty(PropertyName = "wStatus")]
        public string wStatus { get; set; }

        [JsonProperty(PropertyName = "wUpdBy")]
        public long wUpdBy { get; set; }

        [JsonProperty(PropertyName = "wImportRid")]
        public long wImportRid { get; set; }

        [JsonProperty(PropertyName = "wSeqNo")]
        public long wSeqNo { get; set; }

        [JsonProperty(PropertyName = "wFundInRid")]
        public long wFundInRid { get; set; }

        [JsonProperty(PropertyName = "wFundOutRid")]
        public long wFundOutRid { get; set; }

        [JsonProperty(PropertyName = "wPropsChipRollTranRid")]
        public long wPropsChipRollTranRid { get; set; }


        [JsonProperty(PropertyName = "wHasSeat")]
        public char wHasSeat { get; set; }


        [JsonProperty(PropertyName = "wSeatNo")]
        public int wSeatNo { get; set; }
    }
}