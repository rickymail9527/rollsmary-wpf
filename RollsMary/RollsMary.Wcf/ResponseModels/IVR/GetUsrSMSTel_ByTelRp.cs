using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.IVR {
    [DataContract]
    public class GetUsrSMSTel_ByTelRp {

        [DataMember]
        public string msg { get; set; }

        [DataMember]
        public bool wStatus { get; set; }
    }
}