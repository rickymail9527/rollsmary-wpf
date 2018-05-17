using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetCheckInServiceRt : BaseRt {
        [DataMember]
        public long pBookingRid { get; set; }

        [DataMember]
        public long pPackageId { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
