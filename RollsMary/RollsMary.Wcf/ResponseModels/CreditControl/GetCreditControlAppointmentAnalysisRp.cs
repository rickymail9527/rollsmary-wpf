using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl { 

    [DataContract]
    public class GetCreditControlAppointmentAnalysisRp : BaseListRp  {

        [DataMember]
        public List<GetCreditControlAppointmentAnalysisResult> wLst { get; set; }
    }
}