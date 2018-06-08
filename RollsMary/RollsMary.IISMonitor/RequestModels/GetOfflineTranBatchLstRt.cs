using System.Runtime.Serialization;

namespace RollsMary.IISMonitor.RequestModels {
    [DataContract]
    public class GetOfflineTranBatchLstRt {
        [DataMember]
        public long? pRowID { get; set; }
    }
}
