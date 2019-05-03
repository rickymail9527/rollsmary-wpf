using RollsMary.Data.DataContext.CreditControlContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class SetCreditControlAppointmentRt : BaseRt {

        [DataMember]
        public List<GetCreditControlAppointment_ByRowIDResult> pLst { get; set; }
    }
}