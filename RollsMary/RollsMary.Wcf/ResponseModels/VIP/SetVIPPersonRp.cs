using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    [DataContract]
    public class SetVIPPersonRp : BaseRp {
        [DataMember]
        public long wVIPPersonRid { get; set; }
    }
}