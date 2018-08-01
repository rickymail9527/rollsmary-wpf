using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetAirportListForBookingRt : BaseRt {
        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public string pCode { get; set; }

        [DataMember]
        public string pCity { get; set; }

    }

}
