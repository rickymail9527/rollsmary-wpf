using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetStockAdjustmentItemRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; }
    }
}
