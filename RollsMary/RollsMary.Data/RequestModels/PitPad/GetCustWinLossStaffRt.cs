using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {

    [DataContract]
    public class GetCustWinLossStaffRt : BaseListRt {

        [DataMember]
        public long pCustWinLossTranRID { get; set; }

        [DataMember]
        public long pOperateTranDtlRID { get; set; }
    }
}