using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Telebet {
    [DataContract]
    public class SetProcessTelebetTranRp : BaseRp {
        [DataMember]
        public long wData { get; set; }
    }
}