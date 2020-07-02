using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetStockMovementDtlRt : BaseRt {
        [DataMember]
        public long pRowId { get; set; }
    }
}
