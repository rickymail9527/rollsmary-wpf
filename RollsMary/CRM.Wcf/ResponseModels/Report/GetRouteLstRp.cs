using CRM.Data.DataContext.ReportDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Report {
    [DataContract]
    public class GetRouteLstRp : BaseRp {
        [DataMember]
        public List<GetRouteLst_ReportResult> wLst { get; set; }
    }
}