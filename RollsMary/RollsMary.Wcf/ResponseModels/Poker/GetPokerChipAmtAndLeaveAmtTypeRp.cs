using RollsMary.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Poker {
    [DataContract]
    public class GetPokerChipAmtAndLeaveAmtTypeRp : BaseListRp {
        [DataMember]
        public List<GetPokerChipAmtAndLeaveAmtTypeResult> wLst { get; set; }
    }
}
