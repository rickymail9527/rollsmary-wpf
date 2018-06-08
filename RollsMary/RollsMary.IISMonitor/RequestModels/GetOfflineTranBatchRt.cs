using System.Runtime.Serialization;

namespace RollsMary.IISMonitor.RequestModels {
    [DataContract]
    public class GetOfflineTranBatchRt {
        [DataMember]
        public long pRowID { get; set; }
    }
}
