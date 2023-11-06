using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class GetCustWinLossStaffRt : BaseListRt {

        [DataMember]
        public long pCustWinLossTranRID { get; set; }

        [DataMember]
        public long pOperateTranDtlRID { get; set; }
    }
}