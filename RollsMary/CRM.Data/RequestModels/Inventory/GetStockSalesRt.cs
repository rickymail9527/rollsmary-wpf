using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetStockSalesRt : BaseListRt {
        [DataMember]
        public long pRowID { get; set; }

    }
}
