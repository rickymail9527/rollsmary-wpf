using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetAdditionalExpensesByPackageIdRt : BaseListRt {
        [DataMember]
        public long pPackageId { get; set; }
    }
}
