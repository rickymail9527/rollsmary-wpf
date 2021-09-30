using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockSalesReportRp : BaseRp {
        [DataMember]
        public byte[] wData { get; set; }
    }
}