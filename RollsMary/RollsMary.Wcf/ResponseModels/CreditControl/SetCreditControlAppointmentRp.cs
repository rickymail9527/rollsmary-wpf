using RollsMary.Data.DataContext.CreditControlContext;
using System.Runtime.Serialization;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class SetCreditControlAppointmentRp : BaseListRp {

        [DataMember]
        public List<SetCreditControlAppointmentResult> wLst { get; set; }
    }
}