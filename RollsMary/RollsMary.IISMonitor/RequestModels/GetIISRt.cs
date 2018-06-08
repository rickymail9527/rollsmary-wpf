using System.Runtime.Serialization;

namespace RollsMary.IISMonitor.RequestModels {
    [DataContract]
    public class GetIISRt {
        [DataMember]
        public long? pRowID { get; set; }
    }
}
