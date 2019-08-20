using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    public class GetLockServiceCounterForHotelRequestRt : BaseRt {
        [DataMember]
        public long pHotelRequestRid { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
