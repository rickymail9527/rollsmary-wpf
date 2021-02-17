using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetStockSalesReportRt : BaseListRt {
        [DataMember]
        public string pXMLFilter { get; set; }
    }
}
