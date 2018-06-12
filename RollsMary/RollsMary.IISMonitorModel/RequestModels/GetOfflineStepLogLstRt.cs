using System.Runtime.Serialization;

namespace RollsMary.IISMonitorModel.RequestModels {
    [DataContract]
    public class GetOfflineStepLogLstRt {
        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public char? pStatus { get; set; }
    }
}
