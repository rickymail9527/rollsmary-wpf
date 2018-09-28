using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingFerryTicketsAllotmentLstRt : BaseRt {
        [DataMember]
        public long? pRouteRid { get; set; }
        [DataMember]
        public long? pCounterRid { get; set; }
        [DataMember]
        public string pFromTicketNo { get; set; }
        [DataMember]
        public string pToTicketNo { get; set; }
        [DataMember]
        public string pTicketType { get; set; }
        [DataMember]
        public string pLangCd { get; set; }
        [DataMember]
        public int? pPageNum { get; set; }
        [DataMember]
        public int? pPageSize { get; set; }
    }
}