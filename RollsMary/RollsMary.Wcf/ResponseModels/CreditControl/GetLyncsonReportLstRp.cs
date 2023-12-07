using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl { 

    [DataContract]
    public class GetLyncsonReportLstRp : BaseListRp  {

        [DataMember]
        public List<GetLyncsonReportLstResult> wLst { get; set; }
    }
}