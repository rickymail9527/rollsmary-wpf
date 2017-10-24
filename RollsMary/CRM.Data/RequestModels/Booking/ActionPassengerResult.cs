using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class ActionPassengerResult : BaseRt {

        [DataMember]
        public List<SetPassengerTravelDocResult> pSetPassengerTravelDocResult { get; set; }

        [DataMember]
        public SetPassengerDetailsResult pPassengerDetailsResult { get; set; }

        [DataMember]
        public List<AdditionalExpensesResult> pAdditionalExpenseResult { get; set; }

        [DataMember]
        public List<GetAirTicketRouteLstResult> pAirTicketRoutesResult { get; set; }

    }
}
