using CRM.Data.DataContext.ReportDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Report {
    [DataContract]
    public class GetTravelAgencyList_ReportRp : BaseListRp {
        [DataMember]
        public List<GetTravelAgencyList_ReportResult> wLst { get; set; }
    }
}