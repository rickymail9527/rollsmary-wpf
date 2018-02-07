using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl { 

    [DataContract]
    public class GetCreditControlAppointmentRp : BaseListRp  {

        [DataMember]
        public List<GetCreditControlAppointmentResult> wLst { get; set; }
    }
}