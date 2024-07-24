using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingGolfCourseRt : BaseRt {

        [DataMember]
        public long pRequestRid { get; set; }

    }
}
