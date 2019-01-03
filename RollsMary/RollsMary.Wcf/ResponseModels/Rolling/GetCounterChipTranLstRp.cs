using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    public class GetCounterChipTranLstRp : BaseListRp {
        [DataMember]
        public List<GetCounterChipTranListResult> wLst { get; set; }
    }
}