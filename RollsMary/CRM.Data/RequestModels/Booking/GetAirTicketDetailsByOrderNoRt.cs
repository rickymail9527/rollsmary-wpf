using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetAirTicketDetailsByOrderNoRt : BaseRt {
        [DataMember]
        public string pOrderNo { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}

