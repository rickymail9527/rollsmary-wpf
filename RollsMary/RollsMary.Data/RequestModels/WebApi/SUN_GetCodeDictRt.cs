using System.Runtime.Serialization;
//use for report return
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]

    public class SUN_GetCodeDictRt {
        [DataMember]
        public string key { get; set; }       
        [DataMember]
        public string lang { get; set; }
    }
}
