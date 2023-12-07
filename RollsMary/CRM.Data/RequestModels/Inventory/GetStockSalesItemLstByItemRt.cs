using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetStockSalesItemLstByItemRt : BaseListRt {
        [DataMember]
        public long? pWarehouseRid { get; set; }
        [DataMember]
        public long? pItemRid { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public int? pQty { get; set; }
    }
}
