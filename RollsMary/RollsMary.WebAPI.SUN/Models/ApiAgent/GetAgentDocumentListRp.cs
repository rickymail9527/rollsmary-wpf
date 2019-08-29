using System.Collections.Generic;
using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;

namespace RollsMary.WebAPI.SUN.Models.ApiAgent
{
    public class GetAgentDocumentListRp : SUNCRMApiResponseBase
    {
        [JsonProperty("recordCount")]
        public int RecordCount { get; set; }
        [JsonProperty("result")]
        public List<GetDocumentByCategoryTypeRp> Result { get; set; }
    }
}