using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.ApiAgent
{
    public class SetAgentDocumentsRp : SUNCRMApiResponseBase
    {
        [JsonProperty("result")]
        public List<long> DocumentResult { get; set; }
    }
}