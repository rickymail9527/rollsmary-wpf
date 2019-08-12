using RollsMary.Data.DataContext.PitPadContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetCustWinLossStaffRp : BaseListRp {

        [DataMember]
        public List<GetCustWinLossStaffResult> wLst { get; set; }
    }
}