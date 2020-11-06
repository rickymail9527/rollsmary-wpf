using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetCreditControlAppointmentNoticeRp : BaseListRp {

        [DataMember]
        public List<GetCreditControlAppointmentNoticeResult> wLst { get; set; }
    }
}