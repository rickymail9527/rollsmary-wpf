using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Report {
    [DataContract]
    public class OPDB_GetReportOperateCompOptLst_REPORTRp : BaseRp {
        [DataMember]
        public List<Data.WS_OPDB.OPDB_GetReportOperateCompOptLst_REPORTResult> mLst { get; set; } 
    }
}