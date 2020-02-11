using Newtonsoft.Json;

namespace RollsMary.WebAPI.SC.Models.RequestModel {
    public class SC_GetCompanyLstV2Rt {
        [JsonProperty("ipAddress")]
        public string pIPAddress { get; set; }

        [JsonProperty("longitude")]
        public float? pLongitude { get; set; }

        [JsonProperty("latitude")]
        public float? pLatitude { get; set; }
    }
}