using CRM.Data.DataContext.ReportDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Report {

    [DataContract]
    public class GetHotel_ReportRp : BaseListRp {

        [DataMember]
        public List<GetHotel_ReportResult> wLst { get; set; }
    }
}