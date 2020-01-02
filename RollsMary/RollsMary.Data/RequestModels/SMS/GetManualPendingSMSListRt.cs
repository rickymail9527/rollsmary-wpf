using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMS {
    public class GetManualPendingSMSListRt {
        [DataMember]
        public DateTime? pStartDateTime { get; set; }

        [DataMember]
        public DateTime? pEndDateTime { get; set; }

        [DataMember]
        public int pPage { get; set; }

        [DataMember]
        public int pPageSize { get; set; }
    }
}
