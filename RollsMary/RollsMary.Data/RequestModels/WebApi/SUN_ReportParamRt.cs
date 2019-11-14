using System.Runtime.Serialization;
//use for report return
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]

    public class SUN_ReportParamRt {
        [DataMember]
        public string uri_host { get; set; }
        [DataMember]
        public int uri_port { get; set; }
        [DataMember]
        public string token { get; set; }
    }
}
