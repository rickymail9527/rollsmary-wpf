using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditControl.Domain {
    [Serializable]
    [JsonObject]
    public class SetCreditControlAssetDomain {
        public long RowID { get; set; }
        public int CompNo { get; set; }
        public string CageCodeIn { get; set; }
        public string AgentCodeIn { get; set; }
        public string AssetType { get; set; }
        public string Content { get; set; }
        public string ContentRemark { get; set; }
        public string CurrCode { get; set; }
        public decimal EstimateAmt { get; set; }
        public long DocumentRID { get; set; }
        public char RecStatus { get; set; }
        public long UpdBy { get; set; }
        public char RecordState { get; set; }
    }
}