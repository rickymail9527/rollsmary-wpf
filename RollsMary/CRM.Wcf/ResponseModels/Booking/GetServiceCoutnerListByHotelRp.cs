using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetServiceCoutnerListByHotelRp : BaseRp {
        [DataMember]
        public List<GetServiceCoutnerListByHotelResult> wLst { get; set; }

    }
}