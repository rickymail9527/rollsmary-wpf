using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetStockSalesItemLstByAgentRt : BaseListRt {
        [DataMember]
        public long? pWarehouseRid { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }       
    }
}
