using FluentValidation.Attributes;
using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.Validator.CreditControl;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditControl {
    [JsonObject]
    [Validator(typeof(SetCreditControlAssetValidator))]
    public class SetCreditControlAsset {
        [JsonProperty("rowID")]
        public long RowID { get; set; }
        [JsonProperty("compNo")]
        public int CompNo { get; set; }
        [JsonProperty("cageCodeIn")]
        public string CageCodeIn { get; set; }
        [JsonProperty("agentCodeIn")]
        public string AgentCodeIn { get; set; }
        [JsonProperty("assetType")]
        public string AssetType { get; set; }
        [JsonProperty("content")]
        public string Content { get; set; }
        [JsonProperty("contentRemark")]
        public string ContentRemark { get; set; }
        [JsonProperty("currCode")]
        public string CurrCode { get; set; }
        [JsonProperty("estimateAmt")]
        public decimal EstimateAmt { get; set; }
        [JsonProperty("documentRID")]
        public long DocumentRID { get; set; }
        [JsonProperty("recStatus")]
        public char RecStatus { get; set; }
        [JsonProperty("recordState")]
        public RecordStatus RecordState { get; set; }
    }
}