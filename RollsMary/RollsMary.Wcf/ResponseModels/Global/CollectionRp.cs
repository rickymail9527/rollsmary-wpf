using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels {
    [DataContract(Name = "{0}CollectionRp")]
    public class CollectionRp<T> : BaseListRp {
        [DataMember]
        public List<T> wLst { get; set; }
    }
}