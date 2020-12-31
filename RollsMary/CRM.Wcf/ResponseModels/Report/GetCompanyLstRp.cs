using CRM.Data.DataContext.ReportDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Report {
    [DataContract]
    public class GetCompanyLstRp : BaseListRp {

        [DataMember]
        public List<GetCompanyLstForReportResult> wLst { get; set; }
    }
}