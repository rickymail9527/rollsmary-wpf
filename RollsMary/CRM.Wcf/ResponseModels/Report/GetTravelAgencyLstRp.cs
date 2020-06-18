using CRM.Data.DataContext.ReportDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Report {
    [DataContract]
    public class GetTravelAgencyLstRp : BaseListRp {
        [DataMember]
        public List<GetTravelAgencyLst_ReportResult> wLst { get; set; }
    }
}