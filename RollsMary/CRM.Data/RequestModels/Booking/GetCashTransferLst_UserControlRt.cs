using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetCashTransferLst_UserControlRt : BaseListRt {
        [DataMember]
        public long? pBookingRid { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
