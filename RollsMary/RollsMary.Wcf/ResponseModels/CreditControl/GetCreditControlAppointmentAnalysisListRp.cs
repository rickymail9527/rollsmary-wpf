using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl { 

    [DataContract]
    public class GetCreditControlAppointmentAnalysisListRp : BaseListRp  {

        [DataMember]
        public List<GetCreditControlAppointmentAnalysisListResult> wLst { get; set; }
    }
}