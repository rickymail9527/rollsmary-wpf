using RollsMary.Data.DataContext.PitPadContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetCustWinLossRp : BaseListRp {

        [DataMember]
        public List<GetCustWinLoss_PLACEResult> wLst { get; set; }
    }
}