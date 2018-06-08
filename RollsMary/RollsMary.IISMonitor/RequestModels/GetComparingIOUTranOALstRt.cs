using System;
using System.Runtime.Serialization;

namespace RollsMary.IISMonitor.RequestModels {
    [DataContract]
    public class GetComparingIOUTranOALstRt {
        [DataMember]
        public DateTime pLastOfflineDateTime { get; set; }

        [DataMember]
        public int pCompNo { get; set; }
    }
}
