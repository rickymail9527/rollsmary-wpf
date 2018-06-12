using System.Runtime.Serialization;

namespace RollsMary.IISMonitorModel.RequestModels {
    [DataContract]
    public class GetOfflineTranLstRt {
        [DataMember]
        public long? pRowID { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }
    }
}
