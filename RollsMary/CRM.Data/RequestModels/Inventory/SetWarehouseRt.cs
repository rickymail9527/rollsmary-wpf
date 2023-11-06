using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class SetWarehouseRt : BaseListRt {
        [DataMember]
        public List<GetWarehouseResult> pLst { get; set; }

    }
}