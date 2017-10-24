using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class ActionBookingTravelPackageRt : BaseRt {

        [DataMember]
        public SetBookingResult pBookingResult { get; set; }

        [DataMember]
        public GetBookingTravelPackageResult pBookingTravelPackageResult { get; set; }

        [DataMember]
        public List<ActionClientTravelPackageResult> pActionClientTravelPackageResult { get; set; }

        [DataMember]
        public List<SetPassengerDetailsResult> pPassengerDetailsResult { get; set; }

        [DataMember]
        public List<SetPassengerTravelDocResult> pSetPassengerTravelDocResult { get; set; }
        [DataMember]
        public List<SeteVoucherResult> pVoucherResult { get; set; }
        [DataMember]
        public List<AdditionalExpensesResult> pAdditionalExpenses { get; set; }

    }
}
