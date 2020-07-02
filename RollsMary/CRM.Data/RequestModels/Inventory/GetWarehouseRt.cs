using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetWarehouseRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; }
    }
}
