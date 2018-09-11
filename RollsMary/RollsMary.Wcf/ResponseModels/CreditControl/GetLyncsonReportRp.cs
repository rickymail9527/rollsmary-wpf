using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl { 

    [DataContract]
    public class GetLyncsonReportRp : BaseListRp  {

        [DataMember]
        public List<GetLyncsonReportResult> wLst { get; set; }
    }
}