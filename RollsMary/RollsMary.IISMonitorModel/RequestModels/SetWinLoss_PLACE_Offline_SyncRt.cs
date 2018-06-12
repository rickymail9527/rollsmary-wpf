using System.Runtime.Serialization;

namespace RollsMary.IISMonitorModel.RequestModels {
    [DataContract]
    public class SetWinLoss_PLACE_Offline_SyncRt {
        [DataMember]
        public string pParamUpdateXMLStr { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public long pCustWinLossRID { get; set; }

        [DataMember]
        public long pOfflineDtlRID { get; set; }
    }
}
