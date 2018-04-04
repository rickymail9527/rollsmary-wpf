using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingPrivatePlaneRt : BaseRt {
        [DataMember]
        public long pBookingRid { get; set; }

        [DataMember]
        public long pTravelPackageRid { get; set; }

        [DataMember]
        public long? pBookingPrivatePlaneRid { get; set; }

        [DataMember]
        public List<GetBookingPrivatePlaneResult> pLst { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}


