using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {
    [DataContract]
    public class SetCustWinLossStaffRp : BaseRp {
        [DataMember]
        public List<SetCustWinLossStaffResult> wLst { get; set; }
    }
}