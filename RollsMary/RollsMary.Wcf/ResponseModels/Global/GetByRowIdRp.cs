using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels {
    [DataContract(Name = "{0}Rp")]
    public class GetByRowIdRp<T> : BaseRp {
        [DataMember]
        public T wResult { get; set; }
    }
}