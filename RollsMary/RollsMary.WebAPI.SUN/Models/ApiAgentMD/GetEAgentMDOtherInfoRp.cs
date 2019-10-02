using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiAgentMD
{
    public class GetEAgentMDOtherInfoRp
    {
        [JsonProperty("rowID")]
        public long RowID{ get; set; }
        [JsonProperty("category")]
        public string wCategory{ get; set; }
        [JsonProperty("seq")]
        public int wSeq{ get; set; }
        [JsonProperty("fromYear")]
        public int wFromYear { get; set; }
        [JsonProperty("fromMonth")]
        public int wFromMonth { get; set; }
        [JsonProperty("toYear")]
        public int wToYear { get; set; }
        [JsonProperty("toMonth")]
        public int wToMonth { get; set; }
        [JsonProperty("otherComp")]
        public string wOtherComp{ get; set; }
        [JsonProperty("operateTopAmt")]
        public decimal wOperateTopAmt{ get; set; }
        [JsonProperty("operateAvgAmt")]
        public decimal wOperateAvgAmt{ get; set; }
        [JsonProperty("currCode")]
        public string wCurrCode{ get; set; }
        [JsonProperty("rollingMonthAmt")]
        public decimal wRollingMonthAmt{ get; set; }
        [JsonProperty("detailRemark")]
        public string wDetailRemark{ get; set; }
        [JsonProperty("detailValue")]
        public string wDetailValue{ get; set; }
        [JsonProperty("creditAmt")]
        public decimal wCreditAmt{ get; set; }
        [JsonProperty("outstandingAmt")]
        public decimal wOutstandingAmt{ get; set; }
        [JsonProperty("creditDate")]
        public System.Nullable<System.DateTime> wCreditDate{ get; set; }
        [JsonProperty("otherCasino")]
        public string wOtherCasino{ get; set; }
        [JsonProperty("capitalAmt")]
        public decimal wCapitalAmt{ get; set; }
        [JsonProperty("updBy")]
        public long wUpdBy { get; set; }
        [JsonProperty("updDt")]
        public System.DateTime wUpdDt { get; set; }
        [JsonProperty("remark")]
        public string wRemark { get; set; }
        [JsonProperty("updByCName")]
        public string wUpdCName { get; set; }
        [JsonProperty("updByNickName")]
        public string wUpdNickName { get; set; }
    }
}