using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingGolfCourseByBookingRidRt : BaseRt {

        [DataMember]
        public long pBookingRid { get; set; }

        [DataMember]
        public string pLangCd { get; set; }

    }
}
