using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Wcf.ResponseModels.Report {

    [DataContract]
    public class GetReportListRp : BaseRp {

        [DataMember]
        public List<GetReportListResult> mLst { get; set; }
    }
}