using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class GetIOUTranForCounterRp : BaseListRp{
        [DataMember]
        public List<GetIOUTranForCounterResult> wList { get; set; }
    }
}