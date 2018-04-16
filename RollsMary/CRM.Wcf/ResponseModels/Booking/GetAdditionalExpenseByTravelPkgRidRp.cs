using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetAdditionalExpenseByTravelPkgRidRp : BaseListRp {

        [DataMember]
        public List<GetAdditionalExpenseByTravelPkgRidResult> wLst { get; set; }
    }
}