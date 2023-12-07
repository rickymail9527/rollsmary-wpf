using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class GetChipTranForCounterRp : BaseListRp {
        [DataMember]
        public List<GetChipTranForCounterResult> wList { get; set; }
    }
}