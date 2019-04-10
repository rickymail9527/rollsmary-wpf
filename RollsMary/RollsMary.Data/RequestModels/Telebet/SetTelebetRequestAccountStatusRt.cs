using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SetTelebetRequestAccountStatusRt : BaseRt {

        [DataMember]
        public List<TelebetAccountStatus> pDataLst { get; set; }

    }

    public class TelebetAccountStatus {
        public long RowID { get; set; }
        public string ApprovedStatus { get; set; }
        public string WorldCheckStatus { get; set; }
        public string RecStatus { get; set; }
        public long UpdBy { get; set; }
        public DateTime UpdDt { get; set; }
        public string RecordState { get; set; }
    }
}
