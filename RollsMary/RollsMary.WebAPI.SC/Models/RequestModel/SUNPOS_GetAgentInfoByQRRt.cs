using System.Runtime.Serialization;
using Newtonsoft.Json;

namespace RollsMary.WebAPI.SC.Models.RequestModel {
    [DataContract]
    public class SUNPOS_GetAgentInfoByQRRt {
        [JsonProperty(PropertyName = "qr_string")]
        public string wQRString { get; set; }
    }
}