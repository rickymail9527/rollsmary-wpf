using System;
using System.Runtime.Serialization;

namespace RollsMary.IISMonitorModel.RequestModels {
    [DataContract]
    public class CheckOfflineOARt {
        [DataMember]
        public DateTime? pLastOfflineDateTime { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public int? pMainCompNo { get; set; }
    }
}
