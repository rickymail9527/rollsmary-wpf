using CRM.Data.DataContext.InventoryDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class SetWarehouseRt : BaseRt {
        [DataMember]
        public List<GetWarehouseResult> pLst { get; set; }
    }
}