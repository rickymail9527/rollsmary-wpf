using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {
    [DataContract]
    public class GetCustWinLossIPadTableAmtRp : SetBaseRp {
        [DataMember]
        public List<GetCustWinLossIPadTableAmtResult> wLst { get; set; }
    }
}