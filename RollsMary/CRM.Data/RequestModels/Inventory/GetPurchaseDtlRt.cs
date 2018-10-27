using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetPurchaseDtlRt : BaseListRt {
        [DataMember]
        public long pPurchaseRid { get; set; }

    }
}
