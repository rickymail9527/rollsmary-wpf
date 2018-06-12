using System;
using System.Runtime.Serialization;

namespace RollsMary.IISMonitorModel.RequestModels {
    [DataContract]
    public class GetOfflineOALstRt {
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

        [DataMember]
        public int pPageNum { get; set; } = 1;

        [DataMember]
        public int pPageSize { get; set; } = int.MaxValue;
    }
}
