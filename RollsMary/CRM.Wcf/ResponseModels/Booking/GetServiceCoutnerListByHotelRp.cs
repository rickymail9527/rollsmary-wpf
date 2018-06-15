using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetServiceCoutnerListByHotelRp : BaseListRp {
        [DataMember]
        public List<GetServiceCoutnerListByHotelResult> wLst { get; set; }

    }
}