using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetSMSAdditionalExpensesBookingRp : BaseRp {
        [DataMember]
        public List<GetSMSAdditionalExpensesBookingResult> wLst { get; set; }
    }
}