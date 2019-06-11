using RollsMary.Data.DataContext.PitPadContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {
    [DataContract]
    public class SetCustWinLossDtl_DraftRt : BaseRt {
        [DataMember]
        public List<GetCustWinLossDtl_DraftResult> pLst { get; set; }

    }
}
