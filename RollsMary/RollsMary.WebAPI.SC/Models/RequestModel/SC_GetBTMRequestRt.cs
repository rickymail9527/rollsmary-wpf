using System.Runtime.Serialization;
using Newtonsoft.Json;

namespace RollsMary.WebAPI.SC.Models.RequestModel
{
    [DataContract]
    public class SC_GetBTMRequestRt {
        [JsonProperty(PropertyName = "requestID")]
        public long pRequestID { get; set; }
        [JsonProperty(PropertyName = "token")]
        public string ptoken { get; set; }
    }

}

