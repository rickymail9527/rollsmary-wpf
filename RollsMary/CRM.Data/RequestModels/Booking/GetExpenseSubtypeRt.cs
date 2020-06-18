using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetExpenseSubtypeRt : BaseRt {
        [DataMember]
        public long pExpenseTypeId { get; set; }

        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}
