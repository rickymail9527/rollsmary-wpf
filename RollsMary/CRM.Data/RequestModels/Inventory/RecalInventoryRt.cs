using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class RecalInventoryRt : BaseRt {
        [DataMember]
        public long wItemRid { get; set; }

        [DataMember]
        public long wInWarehouseRid { get; set; }

        [DataMember]
        public long wOutWarehouseRid { get; set; }

        [DataMember]
        public long wPurchaseRid { get; set; }
    }
}
