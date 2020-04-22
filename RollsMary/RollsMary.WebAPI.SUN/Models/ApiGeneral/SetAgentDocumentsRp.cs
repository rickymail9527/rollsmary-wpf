using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiGeneral {
    public class SetAgentDocumentsRp : SUNCRMApiResponseBase {
        [JsonProperty("result")]
        public List<long> DocumentResult { get; set; }
    }
}