using RollsMary.Data.DataContext.PitPadContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {
    [DataContract]
    public class GetQuickTranRequestByStaffRp : BaseListRp {
        [DataMember]
        public List<GetQuickTranRequestByStaffResult> wLst { get; set; }
    }
}