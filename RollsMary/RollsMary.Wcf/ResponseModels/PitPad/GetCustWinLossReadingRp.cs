using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {
    [DataContract]
    public class GetCustWinLossReadingRp : BaseListRp {
        [DataMember]
        public List<GetCustWinLossReadingResult> wLst { get; set; }
    }
}