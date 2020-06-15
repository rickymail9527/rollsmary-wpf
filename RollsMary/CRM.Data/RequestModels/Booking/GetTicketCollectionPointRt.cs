using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetTicketCollectionPointRt : BaseRt {
        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pBookingType { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }

}
