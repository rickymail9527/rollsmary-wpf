using System.Runtime.Serialization;

namespace RollsMary.WebAPI.UE.Models.RequestModels {
    [DataContract]
    public class SUN_GetCodeDictRt {
        [DataMember]
        public string key { get; set; }
        [DataMember]
        public string lang { get; set; }
    }
}