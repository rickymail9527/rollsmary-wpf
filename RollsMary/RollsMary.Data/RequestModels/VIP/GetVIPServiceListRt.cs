using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    public class GetVIPServiceListRt : BaseListRt {
        [DataMember]
        public long? pRowID { get; set; }

        [DataMember]
        public DateTime? pFromDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }


        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long? pUsrId { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

    }
}
