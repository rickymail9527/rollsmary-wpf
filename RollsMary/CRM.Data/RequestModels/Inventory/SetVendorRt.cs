using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class SetVendorRt : BaseListRt {
        [DataMember]
        public List<GetVendorResult> pLst { get; set; }

    }
}