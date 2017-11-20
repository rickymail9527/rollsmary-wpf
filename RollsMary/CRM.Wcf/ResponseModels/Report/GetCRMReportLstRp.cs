using CRM.Data.DataContext.ReportDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Report {
    [DataContract]
    public class GetCRMReportLstRp : BaseListRp {
        [DataMember]
        public List<GetCRMReportLstResult> wLst { get; set; }
    }
}