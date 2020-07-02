using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetStockSalesItemLstByAgentRt : BaseRt {
        [DataMember]
        public long? pWarehouseRid { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
