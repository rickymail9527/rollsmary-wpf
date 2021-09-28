using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.SCM.Models.RequestModels {
    public class CustDailyInfoRt {
        [JsonProperty(PropertyName = "date")]
        public DateTime pDate { get; set; }

    }
}