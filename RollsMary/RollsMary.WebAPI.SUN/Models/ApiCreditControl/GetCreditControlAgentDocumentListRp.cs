using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiCreditControl {
    public class GetCreditControlAgentDocumentListRp : SUNCRMApiResponseBase {
        [JsonProperty("recordCount")]
        public int RecordCount { get; set; }
        [JsonProperty("result")]
        public List<GetDocumentByCategoryTypeRp> Result { get; set; }
    }
}