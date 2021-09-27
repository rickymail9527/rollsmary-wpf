
using Newtonsoft.Json;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditControl {
    public class GetCreditControlAssetByAgentCodeInItemRp {
        [JsonProperty("rowID")]
        public System.Nullable<long> RowID { get; set; }
        [JsonProperty("compNo")]
        public System.Nullable<int> CompNo { get; set; }
        [JsonProperty("cageCodeIn")]
        public string CageCodeIn { get; set; }
        [JsonProperty("crtTimestamp")]
        public System.Nullable<System.DateTime> CrtTimestamp { get; set; }
        [JsonProperty("assetType")]
        public string AssetType { get; set; }
        [JsonProperty("content")]
        public string Content { get; set; }
        [JsonProperty("contentRemark")]
        public string ContentRemark { get; set; }
        [JsonProperty("currCode")]
        public string CurrCode { get; set; }
        [JsonProperty("estimateAmt")]
        public System.Nullable<decimal> EstimateAmt { get; set; }
        [JsonProperty("documentRID")]
        public System.Nullable<long> DocumentRID { get; set; }
        [JsonProperty("recStatus")]
        public System.Nullable<char> RecStatus { get; set; }
        [JsonProperty("updBy")]
        public System.Nullable<long> UpdBy { get; set; }
        [JsonProperty("updByCName")]
        public string UpdByCName { get; set; }
        [JsonProperty("updDT")]
        public System.Nullable<System.DateTime> UpdDT { get; set; }
        [JsonProperty("sumEstimateAmtHKD")]
        public System.Nullable<decimal> SumEstimateAmtHKD { get; set; }
    }
}