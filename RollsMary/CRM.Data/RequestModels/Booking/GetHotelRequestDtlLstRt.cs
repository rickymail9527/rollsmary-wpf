using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetHotelRequestDtlLstRt : BaseRt {
        [DataMember]
        public string pHotelRequestRids { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
