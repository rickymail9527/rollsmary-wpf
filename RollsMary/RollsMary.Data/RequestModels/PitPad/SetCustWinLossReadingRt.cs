using RollsMary.Data.DataContext.PitPadContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {
    [DataContract]
    public class SetCustWinLossReadingRt : BaseRt {
        [DataMember]
        public List<GetCustWinLossReadingResult> pLst { get; set; }
    }
}
