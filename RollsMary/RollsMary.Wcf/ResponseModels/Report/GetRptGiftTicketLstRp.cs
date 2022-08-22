using RollsMary.Data.DataContext.SUNERP.ReportContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Report {

    [DataContract]
    public class GetRptGiftTicketLstRp : BaseRp {

        [DataMember]
        public List<GetRptGiftTicketLstResult> wLst { get; set; }
    }
}