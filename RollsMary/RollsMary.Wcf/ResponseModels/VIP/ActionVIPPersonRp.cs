using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    [DataContract]
    public class ActionVIPPersonRp : BaseRp {
        [DataMember]
        public long wVIPPersonRid { get; set; }
    }
}