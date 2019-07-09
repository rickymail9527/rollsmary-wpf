using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {

    [DataContract]
    public class GetSMSAdditionalExpensesBookingRp : BaseListRp {

        [DataMember]
        public List<GetSMSAdditionalExpensesBookingResult> wLst { get; set; }
    }
}