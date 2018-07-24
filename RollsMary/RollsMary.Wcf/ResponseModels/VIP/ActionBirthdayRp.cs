using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.VIP {
    [DataContract]
    public class ActionBirthdayRp : BaseRp {
        [DataMember]
        public long wBirthdayRid { get; set; }
    }
}