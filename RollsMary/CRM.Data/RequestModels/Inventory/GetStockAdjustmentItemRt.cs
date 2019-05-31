using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetStockAdjustmentItemRt : BaseListRt {
        [DataMember]
        public long pRowID { get; set; }
    }
}
