using RollsMary.Data.DataContext.PitPadContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {
    [DataContract]
    public class GetQuickTranRequestByRowIDRp : BaseListRp {
        [DataMember]
        public List<GetQuickTranRequestByRowIDResult> wLst { get; set; }
    }
}