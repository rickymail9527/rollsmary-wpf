using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetStockMovementItemRt : BaseListRt {
        [DataMember]
        public long pRowId { get; set; }

    }
}
