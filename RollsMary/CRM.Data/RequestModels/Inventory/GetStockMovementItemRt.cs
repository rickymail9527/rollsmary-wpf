using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetStockMovementItemRt : BaseRt {
        [DataMember]
        public long pRowId { get; set; }
    }
}
