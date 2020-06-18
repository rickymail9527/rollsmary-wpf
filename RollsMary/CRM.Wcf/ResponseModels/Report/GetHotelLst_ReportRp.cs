using CRM.Data.DataContext.ReportDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Report {
    [DataContract]
    public class GetHotelLst_ReportRp : BaseRp {
        [DataMember]
        public List<GetHotelLst_ReportResult> wLst { get; set; }
    }
}