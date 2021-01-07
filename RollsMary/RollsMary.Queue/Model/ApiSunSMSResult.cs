using Newtonsoft.Json;

namespace RollsMary.Queue.Model
{
    public class ApiSunSMSResult
    {
        /// <summary>
        /// 01 – Success, other number for error code
        /// </summary>
        /// 
        [JsonProperty(PropertyName = "status_code")]
        public string status_code { get; set; }

        [JsonProperty(PropertyName = "message")]
        public string message { get; set; }
        /// <summary>
        /// Message ID or other msg
        /// </summary>
    }
}
