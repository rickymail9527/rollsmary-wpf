using System.Runtime.Serialization;

namespace RollsMary.IISMonitor.RequestModels {
    [DataContract]
    public class SetCounterBalAudit_Offline_SyncRt {
        [DataMember]
        public string pParamUpdateXMLStr { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public long pCounterBalAuditRID { get; set; }

        [DataMember]
        public long pOfflineDtlRID { get; set; }
    }
}
