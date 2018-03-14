using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetAdditionalExpensesByPackageIdRp : BaseListRp {

        [DataMember]
        public List<GetAdditionalExpensesByPackageIdResult> wLst { get; set; }
    }
}