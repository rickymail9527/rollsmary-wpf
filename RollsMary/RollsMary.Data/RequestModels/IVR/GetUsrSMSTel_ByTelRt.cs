using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.IVR {
    [DataContract]
    public class GetUsrSMSTel_ByTelRt : BaseIVRListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pTel { get; set; }
    }
}
