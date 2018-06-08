using System.Runtime.Serialization;

namespace RollsMary.IISMonitor.RequestModels {
    [DataContract]
    public class SetTransferCentre_Offline_SyncRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public long pChipTranRID { get; set; }

        [DataMember]
        public long pOfflineDtlRID { get; set; }
    }
}
