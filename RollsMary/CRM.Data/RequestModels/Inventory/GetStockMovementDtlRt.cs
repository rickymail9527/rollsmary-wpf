using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetStockMovementDtlRt : BaseListRt {
        [DataMember]
        public long pRowId { get; set; }

    }
}
