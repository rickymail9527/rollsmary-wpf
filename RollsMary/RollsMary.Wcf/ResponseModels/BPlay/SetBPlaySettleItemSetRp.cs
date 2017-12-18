using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.BPlay {
    [DataContract]
    public class SetBPlaySettleItemSetRp : BaseRp {
        [DataMember]
        public long wData { get; set; }
        public long? wRtnRecRID { get; set; }
    }
}