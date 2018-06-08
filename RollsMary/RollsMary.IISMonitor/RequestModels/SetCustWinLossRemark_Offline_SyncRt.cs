using System.Runtime.Serialization;

namespace RollsMary.IISMonitor.RequestModels {
    [DataContract]
    public class SetCustWinLossRemark_Offline_SyncRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public long pCustWinLossRID { get; set; }

        [DataMember]
        public long pOfflineDtlRID { get; set; }
    }
}
