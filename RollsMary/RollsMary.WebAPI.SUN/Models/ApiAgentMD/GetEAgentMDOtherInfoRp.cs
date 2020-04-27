using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD {
    public class GetEAgentMDOtherInfoRp {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("category")]
        public string Category { get; set; }
        [JsonProperty("seq")]
        public int Seq { get; set; }
        [JsonProperty("fromYear")]
        public int FromYear { get; set; }
        [JsonProperty("fromMonth")]
        public int FromMonth { get; set; }
        [JsonProperty("toYear")]
        public int ToYear { get; set; }
        [JsonProperty("toMonth")]
        public int ToMonth { get; set; }
        [JsonProperty("otherComp")]
        public string OtherComp { get; set; }
        [JsonProperty("operateTopAmt")]
        public decimal OperateTopAmt { get; set; }
        [JsonProperty("operateAvgAmt")]
        public decimal OperateAvgAmt { get; set; }
        [JsonProperty("currCode")]
        public string CurrCode { get; set; }
        [JsonProperty("rollingMonthAmt")]
        public decimal RollingMonthAmt { get; set; }
        [JsonProperty("detailRemark")]
        public string DetailRemark { get; set; }
        [JsonProperty("detailValue")]
        public string DetailValue { get; set; }
        [JsonProperty("creditAmt")]
        public decimal CreditAmt { get; set; }
        [JsonProperty("outstandingAmt")]
        public decimal OutstandingAmt { get; set; }
        [JsonProperty("creditDate")]
        public System.Nullable<System.DateTime> CreditDate { get; set; }
        [JsonProperty("otherCasino")]
        public string OtherCasino { get; set; }
        [JsonProperty("capitalAmt")]
        public decimal CapitalAmt { get; set; }
        [JsonProperty("updBy")]
        public long UpdBy { get; set; }
        [JsonProperty("updDt")]
        public System.DateTime UpdDt { get; set; }
        [JsonProperty("remark")]
        public string Remark { get; set; }
        [JsonProperty("gamblingType")]
        public string GamblingType { get; set; }
        [JsonProperty("updByCName")]
        public string UpdCName { get; set; }
        [JsonProperty("updByNickName")]
        public string UpdNickName { get; set; }
    }
}