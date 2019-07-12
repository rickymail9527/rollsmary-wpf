using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetVendorRp : BaseListRp {
        [DataMember]
       public List<GetVendorResult> wLst { get; set; }
    }
}