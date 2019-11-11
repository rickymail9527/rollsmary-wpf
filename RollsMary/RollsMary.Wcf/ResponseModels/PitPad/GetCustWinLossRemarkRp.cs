
using RollsMary.Data.DataContext.PitPadContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetCustWinLossRemarkRp : BaseListRp {

        [DataMember]
        public List<GetCustWinLossRemarkResult> wLst { get; set; }
    }
}