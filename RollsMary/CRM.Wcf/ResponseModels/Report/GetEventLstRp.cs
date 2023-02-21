using CRM.Data.DataContext.ReportDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Report {
    [DataContract]
    public class GetEventLstRp : BaseRp {
        [DataMember]
        public List<GetEventLst_ReportResult> wLst { get; set; }
    }
}