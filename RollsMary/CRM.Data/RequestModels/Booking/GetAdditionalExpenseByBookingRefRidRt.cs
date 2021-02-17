using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetAdditionalExpenseByBookingRefRidRt : BaseRt {
        [DataMember]
        public long pBookingRefRid { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
