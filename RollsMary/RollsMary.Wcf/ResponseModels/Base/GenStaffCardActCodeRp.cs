using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GenStaffCardActCodeRp : BaseRp {
        [DataMember]
        public string wActCode { get; set; }
    }
}