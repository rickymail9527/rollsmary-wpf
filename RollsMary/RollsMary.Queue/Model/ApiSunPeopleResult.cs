using Newtonsoft.Json;

namespace RollsMary.Queue.Model {
    public class ApiSunPeopleResult {
        /// <summary>
        /// 01 – Success, other number for error code
        /// </summary>
        /// 
        [JsonProperty(PropertyName = "code")]
        public string code { get; set; }

        [JsonProperty(PropertyName = "result")]
        public string result { get; set; }
        /// <summary>
        /// Message ID or other msg
        /// </summary>
    }
}
