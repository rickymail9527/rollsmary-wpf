using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class SetWarehouseRp : BaseRp {
        [DataMember]
        public List<SetWarehouseResult> wLst { get; set; }
    }
}