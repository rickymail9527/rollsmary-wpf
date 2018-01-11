using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetCashTransferRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; } = 0;

        [DataMember]
        public string pLangCd { get; set; }
    }
}
