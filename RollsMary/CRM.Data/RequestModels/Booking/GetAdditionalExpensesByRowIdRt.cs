using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class GetAdditionalExpensesByRowIdRt : BaseListRt {
        [DataMember]
        public long pRowId { get; set; }

        [DataMember]
        public string pLangcd { get; set; }
    }
}
