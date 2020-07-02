using Newtonsoft.Json;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SC.Models.RequestModel {
    
    [DataContract]
    public class SC_PrintQRCode_PitRt : BaseRt
    {

        [DataMember]
        [JsonProperty(PropertyName = "license_key")]
        public string pLicense_Key { get; set; }

        [DataMember]
        [JsonProperty(PropertyName = "cagecodein")]
        public string pCageCodeIn { get; set; }

        [DataMember]
        [JsonProperty(PropertyName = "qrstr")]
        public string pQRStr { get; set; }

        [DataMember]
        [JsonProperty(PropertyName = "agentcode")]
        public string pAgentCode { get; set; }

        [DataMember]
        [JsonProperty(PropertyName = "agentcname")]
        public string pAgentCName { get; set; }

    }
}
