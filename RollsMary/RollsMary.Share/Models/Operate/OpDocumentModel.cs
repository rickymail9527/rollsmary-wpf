using System;
using System.Runtime.Serialization;

namespace RollsMary.Share.Models {
    [DataContract]
    public class OpDocumentModel {
        [DataMember]
        public long RowID { get; set; }
        [DataMember]
        public int wCompNo { get; set; }
        [DataMember]
        public string wCageCodeIn { get; set; }
        [DataMember]
        public string wRefTable { get; set; }
        [DataMember]
        public long wRefRID { get; set; }

        [DataMember]
        public Guid? wFileDataStreamID { get; set; }
        [DataMember]
        public string wDocName { get; set; }
        [DataMember]
        public string wDocExt { get; set; }
        [DataMember]
        public string wType { get; set; }
        [DataMember]
        public string wCategory { get; set; }
        [DataMember]
        public string wDesc { get; set; }
        [DataMember]
        public char wStatus { get; set; }
        [DataMember]
        public System.Nullable<long> wUpdBy { get; set; }
        [DataMember]
        public System.Nullable<System.DateTime> wUpdDt { get; set; }
        [DataMember]
        public string wSysRemark { get; set; }
        [DataMember]
        public string wUpdByCName { get; set; }
    }
}
