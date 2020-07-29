using System.Runtime.Serialization;
using Newtonsoft.Json;
using RollsMary.Share.Models;

namespace RollsMary.WebAPI.SC.Models.RequestModel {
    [DataContract]
    public class SUNPOS_GetAgentInfoByQRRt : BaseRt {
        [JsonProperty(PropertyName = "qr_string")]
        public string wQRString { get; set; }
    }
}