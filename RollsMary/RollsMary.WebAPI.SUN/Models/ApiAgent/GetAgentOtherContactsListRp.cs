using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiAgent {
    public class GetAgentOtherContactsListRp : SUNCRMApiResponseBase {
        [JsonProperty("recordCount")]
        public int RecordCount { get; set; }
        public List<GetAgentOtherContactsRp> Result { get; set; }
    }
}