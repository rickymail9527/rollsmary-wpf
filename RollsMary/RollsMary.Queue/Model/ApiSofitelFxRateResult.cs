using Newtonsoft.Json;

namespace RollsMary.Queue.Model {
    public class ApiSofitelFxRateResult {
        /// <summary>
        /// 01 – Success, other number for error code
        /// </summary>
        /// 
        [JsonProperty(PropertyName = "msg")]
        public string msg { get; set; }

        [JsonProperty(PropertyName = "msgNo")]
        public string msgNo { get; set; }
        /// <summary>
        /// Message ID or other msg
        /// </summary>
    }
}
