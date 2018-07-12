using CRM.Data.DataContext.BookingDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetUpdateFerryHelicopterTicketsCostRt : BaseRt {
        [DataMember]
        public List<SetUpdateFerryHelicopterTicketsCostResult> pLst { get; set; }

    }
}