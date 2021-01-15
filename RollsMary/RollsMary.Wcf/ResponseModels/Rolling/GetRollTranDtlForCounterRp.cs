using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class GetRollTranDtlForCounterRp : BaseListRp{
        [DataMember]
        public List<GetRollTranDtlForCounterResult> wList { get; set; }
    }
}




