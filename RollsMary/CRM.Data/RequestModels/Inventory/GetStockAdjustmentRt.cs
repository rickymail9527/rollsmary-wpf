using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetStockAdjustmentRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; }
    }
}
