using System.Runtime.Serialization;

namespace RollsMary.IISMonitorModel.RequestModels {
    [DataContract]
    public class GetOfflineTranBatchRt {
        [DataMember]
        public long? pRowID { get; set; }
    }
}
