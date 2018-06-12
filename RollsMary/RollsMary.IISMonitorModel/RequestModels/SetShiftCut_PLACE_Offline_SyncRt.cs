using System.Runtime.Serialization;

namespace RollsMary.IISMonitorModel.RequestModels {
    [DataContract]
    public class SetShiftCut_PLACE_Offline_SyncRt {
        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }

        [DataMember]
        public string bNonceToken { get; set; }

        [DataMember]
        public string pParamUpdateXMLStr { get; set; }

        [DataMember]
        public long pOfflineDtlRID { get; set; }
    }
}
