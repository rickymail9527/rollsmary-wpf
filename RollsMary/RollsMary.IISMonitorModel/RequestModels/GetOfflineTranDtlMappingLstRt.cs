using System.Runtime.Serialization;

namespace RollsMary.IISMonitorModel.RequestModels {
    [DataContract]
    public class GetOfflineTranDtlMappingLstRt {
        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public long? pOfflineRID { get; set; }

        [DataMember]
        public string pMappingStr { get; set; }

        [DataMember]
        public long? pOnlineRID { get; set; }
    }
}
