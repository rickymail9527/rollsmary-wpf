using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V3 {
    public class TelebetPremiumAssignPointRp {
        private long _TelebetTranDtlRowID = 0;
        [JsonProperty(PropertyName = "rollexFundIOLongRowId")]
        public long TelebetTranDtlRowID { get { return _TelebetTranDtlRowID; } set { _TelebetTranDtlRowID = value; } }
    }
}