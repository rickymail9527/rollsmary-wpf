using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class SetCurrencyRateBatchRp : BaseRp {

        [DataMember]
        public long wData { get; set; }
    }
}