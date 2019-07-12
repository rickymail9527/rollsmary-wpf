using RollsMary.Data.DataContext.PitPadContext;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {
    [DataContract]
    public class SetCustWinLossStaffRt : BaseListRt {
        [DataMember]
        public GetCustWinLossStaffResult pData { get; set; }
    }
}
