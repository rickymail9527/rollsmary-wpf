using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetCashTransferCageDtlRt : BaseRt {
        [DataMember]
        public long? pCashTranRid { get; set; }


    }
}
