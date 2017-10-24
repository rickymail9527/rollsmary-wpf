using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.DataContext.AccountingContext;

namespace RollsMary.Wcf.ResponseModels.Report {
    [DataContract]
    public class GetReportAccountingOptLstRp : BaseRp {

        [DataMember]
        public List<GetReportAccountingOptLst_REPORTResult> mLst { get; set; }
    

    }
}