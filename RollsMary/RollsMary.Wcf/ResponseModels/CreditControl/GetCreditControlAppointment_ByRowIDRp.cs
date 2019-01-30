using RollsMary.Data.DataContext.CreditControlContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlAppointment_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetCreditControlAppointment_ByRowIDResult wLst { get; set; }
    }
}