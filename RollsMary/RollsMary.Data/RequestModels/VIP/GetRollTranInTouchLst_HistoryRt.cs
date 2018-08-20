using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    public class GetRollTranInTouchLst_HistoryRt : BaseListRt {
        [DataMember]
        public string pRollTranNo { get; set; }
    }
}
