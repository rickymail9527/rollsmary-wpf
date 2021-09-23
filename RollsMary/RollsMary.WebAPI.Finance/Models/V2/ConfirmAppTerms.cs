using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class ConfirmAppTermsRt {
        [JsonProperty(PropertyName = "rowID")]
        public long pRowID { get; set; }

        [JsonProperty(PropertyName = "actionCd")]
        public string pActionCode { get; set; }
    }

    public class ConfirmAppTermsRp {
        [JsonProperty(PropertyName = "message")]
        public string Message { get; set; }
    }
}