using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetOpenTranRequestLstRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public DateTime? pCurDateTimeFrom { get; set; }

        [DataMember]
        public DateTime? pCurDateTimeTo { get; set; }

        [DataMember]
        public string pAction { get; set; }

        [DataMember]
        public char? pStatus { get; set; }
    }
}
