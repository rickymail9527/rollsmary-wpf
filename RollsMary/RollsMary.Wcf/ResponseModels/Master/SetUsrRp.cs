using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class SetUsrRp : SetBaseRp {
        [DataMember]
        public string NewActionCode { get; set; }

        [DataMember]
        public bool IsGenActionCode { get; set; }
    }
}