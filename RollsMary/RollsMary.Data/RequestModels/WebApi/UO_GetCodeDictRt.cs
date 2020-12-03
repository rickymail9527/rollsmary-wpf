using System.Runtime.Serialization;
//use for report return
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]

    public class UO_GetCodeDictRt {
        [DataMember]
        public string code { get; set; }
        [DataMember]
        public string lang { get; set; }
    }
}
