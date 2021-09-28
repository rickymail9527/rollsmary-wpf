using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V4 {
    public class SetTelebetPropsChipTranRp {
        [JsonProperty(PropertyName = "rollexFundIOLongRowId")]
        public long? RollexFundIOLongRowId { get; set; }
    }
}