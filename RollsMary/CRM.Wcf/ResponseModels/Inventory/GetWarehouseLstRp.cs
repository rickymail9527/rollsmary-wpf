using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetWarehouseLstRp : BaseRp {
        [DataMember]
        public List<GetWarehouseLstResult> wLst { get; set; }
    }
}