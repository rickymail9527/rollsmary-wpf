using System.Runtime.Serialization;

namespace CRM.Data.DataContext.InventoryDataContext {
    public partial class GetPurchaseResult {
        [DataMember]
        public string wMaturityDt { get; set; }

        [DataMember]
        public string wCrtDateTime { get; set; }

        [DataMember]
        public string wUpDateTime { get; set; }

    }
}
