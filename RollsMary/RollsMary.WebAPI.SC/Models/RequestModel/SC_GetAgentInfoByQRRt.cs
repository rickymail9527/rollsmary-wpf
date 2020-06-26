using RollsMary.Share.Models;
using System.Runtime.Serialization;
using Newtonsoft.Json;

namespace RollsMary.WebAPI.SC.Models.RequestModel {
    [DataContract]
    public class GetAgentInfoByQRRt : BaseRt {
        [JsonProperty(PropertyName = "qr_string")]
        public string wQRString { get; set; }
    }
}