using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V3 {
    public class NewTelebetCustomerRp {
        [JsonProperty(PropertyName = "customerRid")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "telbCustomerId")]
        public string TelbCustomerID { get; set; }

        [JsonProperty(PropertyName = "telbCustomerNumId")]
        public string TelbCustomerNumID { get; set; }

    }
}