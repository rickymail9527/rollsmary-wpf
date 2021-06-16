using Newtonsoft.Json;
using RollsMary.Share.Models;using RollsMary.WebAPI.SC.DataContext.ApiSCDataContext;using System.Collections.Generic;using System.Runtime.Serialization;
namespace RollsMary.WebAPI.SC.Models.RequestModel {       
    [DataContract]
    public class SetPitTranRequestApi_IVRRt {
        [DataMember]
        [JsonProperty(PropertyName = "UUID")]
        public string pUUID { get; set; }
        [DataMember]
        [JsonProperty(PropertyName = "AuthAgentCodeIn")]
        public string pAgentCodeIn_Auth { get; set; }
        [DataMember]
        [JsonProperty(PropertyName = "RequestID")]
        public long pRequestID { get; set; }
        [DataMember]
        [JsonProperty(PropertyName = "IVRPwd")]
        public string pIVRPWD { get; set; }
    }
}