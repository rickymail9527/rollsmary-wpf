using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {
    [DataContract]
    public class GetCustWinLossTableStaff_ShifCutRp : SetBaseRp {
        [DataMember]
        public List<GetCustWinLossTableStaff_ShifCutResult> wLst { get; set; }
    }
}