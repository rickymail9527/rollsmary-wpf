using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {
    [DataContract]
    public class SetCustWinLossTranForTableRt : BaseListRt {
        [DataMember]
        public long pWinLossRowID { get; set; }
        [DataMember]
        public long pRollTranID { get; set; }
        [DataMember]
        public string pTableCodeIn { get; set; }
        [DataMember]
        public int pSeatId { get; set; }

        [DataMember]
        public string pSeatType { get; set; }
        [DataMember]
        public string pLineGrp { get; set; }
        [DataMember]
        public long pUpdBy { get; set; }

    }
}
