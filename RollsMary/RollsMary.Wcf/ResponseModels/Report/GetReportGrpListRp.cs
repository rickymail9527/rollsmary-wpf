using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Wcf.ResponseModels.Report {
    [DataContract]
    public class GetReportGrpListRp : BaseRp {
        [DataMember]
        public List<GetReportGrpListResult> mLst { get; set; }
    }
}