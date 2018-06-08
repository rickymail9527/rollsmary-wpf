using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {
    [DataContract]
    public class GetOfflineOALstRt : BaseListRt {
        [DataMember]
        public long? pRowID { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public string pOARefNo { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public DateTime? pUpdDt { get; set; }

        [DataMember]
        public long? pBatchID { get; set; }
    }
}
