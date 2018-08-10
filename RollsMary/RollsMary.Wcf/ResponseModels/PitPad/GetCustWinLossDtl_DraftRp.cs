using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetCustWinLossDtl_DraftRp : BaseListRp {
        [DataMember]
        public List<GetCustWinLossDtl_DraftResult> wLst { get; set; }

    }
}