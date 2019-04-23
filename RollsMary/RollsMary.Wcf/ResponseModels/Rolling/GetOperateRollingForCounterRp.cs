using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class GetOperateRollingForCounterRp : BaseListRp{
        [DataMember]
        public List<GetOperateRollingForCounterResult> wList { get; set; }
    }
}