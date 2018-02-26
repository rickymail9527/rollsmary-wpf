using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetCashTransferCageDtlRt : BaseListRt {
        [DataMember]
        public long? pCashTranID { get; set; }


    }
}
