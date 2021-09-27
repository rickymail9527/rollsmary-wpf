using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockAdjustmentReportRp : BaseRp {
        [DataMember]
        public byte[] wData { get; set; }
    }
}