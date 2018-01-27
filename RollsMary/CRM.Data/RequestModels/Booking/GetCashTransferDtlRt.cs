using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetCashTransferDtlRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; } = 0;
    }
}
