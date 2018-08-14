using RollsMary.Data.DataContext.PitPadContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {
    [DataContract]
    public class GetCustWinLossReadingInfoRp : BaseListRp {
        [DataMember]
        public GetCustWinLossReadingInfoResult wLst { get; set; }
    }
}