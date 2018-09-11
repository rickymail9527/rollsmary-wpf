using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetHotelRequestDtlRt : BaseRt {

        [DataMember]
        public long? pHotelRequestRid { get; set; }

        [DataMember]
        public string pCodes { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}