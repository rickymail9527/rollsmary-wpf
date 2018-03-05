using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetPurchaseRt : BaseListRt {
        [DataMember]
        public long pRowID { get; set; }

    }
}
