using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetHotelDailyCheckInRecordRt : BaseRt {
        [DataMember]
        public List<SetHotelDailyCheckInRecordResult> pLst { get; set; }
    }
}