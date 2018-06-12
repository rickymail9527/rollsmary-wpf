using System.Runtime.Serialization;

namespace RollsMary.IISMonitorModel.RequestModels {
    [DataContract]
    public class SetRolling_Offline_SyncRt {
        [DataMember]
        public string pParamUpdateXMLStr { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public long pRollTranDtlRID { get; set; }

        [DataMember]
        public long pRollTranRID { get; set; }

        [DataMember]
        public long pOfflineDtlRID { get; set; }
    }
}
