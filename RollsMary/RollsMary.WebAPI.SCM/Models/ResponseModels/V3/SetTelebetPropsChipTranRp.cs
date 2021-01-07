using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V3 {
    public class SetTelebetPropsChipTranRp {
        [JsonProperty(PropertyName = "rollexFundIOLongRowId")]
        public long? RollexFundIOLongRowId { get; set; }
    }
}