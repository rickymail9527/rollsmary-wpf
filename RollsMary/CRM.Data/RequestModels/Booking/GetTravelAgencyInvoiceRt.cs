using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetTravelAgencyInvoiceRt : BaseListRt {
        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public long pHotelBookingRid { get; set; }

        [DataMember]
        public long pTravelAgencyInvoiceRid { get; set; }

        [DataMember]
        public long pHotelRid { get; set; }

        [DataMember]
        public string pTravelAgencyInvoiceRefNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pStartDateFrom { get; set; }

        [DataMember]
        public DateTime? pEndDateFrom { get; set; }

        [DataMember]
        public string pStartDate { get; set; }

        [DataMember]
        public string pEndDate { get; set; }
    }
}