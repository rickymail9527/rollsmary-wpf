using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetTicketPricingLstRt : BaseListRt {
        [DataMember]
        public DateTime? pStartDate { get; set; }

        [DataMember]
        public DateTime? pEndDate { get; set; }

        [DataMember]
        public char? pIsSpecialPeriod { get; set; }

        [DataMember]
        public long? pRouteRID { get; set; }

        [DataMember]
        public string pTicketType { get; set; }

        [DataMember]
        public string pClassCd { get; set; }

        [DataMember]
        public string pVehicleType { get; set; }

        [DataMember]
        public char? pStatus { get; set; }
    }
}