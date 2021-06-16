using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.BPlay {
    [DataContract]
    public class SetProcessTelebetTranPlayTypeInfoRt : BaseRt {

        [DataMember]
        public List<TelebetTranPlayTypeInfo> pLst { get; set; }

    }

    public class TelebetTranPlayTypeInfo {

        [DataMember]
        public long RowID { get; set; }

        [DataMember]
        public long AdmissionID { get; set; }

        [DataMember]
        public string PlayType { get; set; }

        [DataMember]
        public string RefNo { get; set; }

        [DataMember]
        public string RecordState { get; set; }
    }
}