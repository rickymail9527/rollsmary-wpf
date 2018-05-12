using CRM.Data.DataContext.ReportDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Report {

    [DataContract]
    public class GetServiceCounter_ReportRp : BaseListRp {

        [DataMember]
        public List<GetServiceCounterResult> wLst { get; set; }
    }
}