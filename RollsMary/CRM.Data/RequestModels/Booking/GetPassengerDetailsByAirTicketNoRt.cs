using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetPassengerDetailsByAirTicketNoRt : BaseRt {

        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pTicketNo { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
