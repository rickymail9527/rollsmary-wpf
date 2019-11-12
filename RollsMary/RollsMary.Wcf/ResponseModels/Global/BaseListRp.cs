using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels {

    [DataContract]
    public abstract class BaseListRp : BaseRp {

        [DataMember]
        public int? wRecordCount { get; set; }
    }
}