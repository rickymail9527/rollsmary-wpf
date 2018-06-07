using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl { 

    [DataContract]
    public class SetLyncsonReportRp : BaseListRp  {

        [DataMember]
        public List<SetLyncsonReportResult> wLst { get; set; }
    }
}