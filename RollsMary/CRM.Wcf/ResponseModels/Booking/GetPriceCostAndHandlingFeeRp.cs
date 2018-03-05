using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetPriceCostAndHandlingFeeRp : BaseListRp {

        [DataMember]
        public List<GetPriceCostAndHandlingFeeResult> wLst { get; set; }
    }
}