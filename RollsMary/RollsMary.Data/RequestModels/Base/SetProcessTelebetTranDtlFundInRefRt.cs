using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class SetProcessTelebetTranDtlFundInRefRt : BaseRt {

        [DataMember]
        public List<TelebetTranDtlFundInRef> pLst { get; set; }
    }

    public class TelebetTranDtlFundInRef {
        public long RowID { get; set; }
        public long AdmissionID { get; set; }
        public long TelebetTranDtlRID { get; set; }
        public string ActionType { get; set; }
        public string UUID { get; set; }
        public long UpdBy { get; set; }
        public DateTime UpdDT { get; set; }
        public string RecordState { get; set; }
    }
}
