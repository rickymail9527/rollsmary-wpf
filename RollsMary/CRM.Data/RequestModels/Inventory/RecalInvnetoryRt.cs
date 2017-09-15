using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class RecalInvnetoryRt : BaseListRt {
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
