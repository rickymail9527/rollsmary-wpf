using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class CheckForeignTourNoRp : BaseRp {
        [DataMember]
        public bool wResult { get; set; }
    }
}