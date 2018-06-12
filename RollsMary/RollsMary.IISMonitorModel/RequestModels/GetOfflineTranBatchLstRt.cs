using System.Runtime.Serialization;

namespace RollsMary.IISMonitorModel.RequestModels {
    [DataContract]
    public class GetOfflineTranBatchLstRt {
        [DataMember]
        public long? pRowID { get; set; }
    }
}
