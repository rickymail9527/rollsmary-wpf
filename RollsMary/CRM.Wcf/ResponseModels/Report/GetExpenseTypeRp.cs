using CRM.Data.DataContext.ReportDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Report {

    [DataContract]
    public class GetExpenseTypeRp : BaseListRp {
        [DataMember]
        public List<GetExpenseType_ReportResult> wLst { get; set; }
    }
}