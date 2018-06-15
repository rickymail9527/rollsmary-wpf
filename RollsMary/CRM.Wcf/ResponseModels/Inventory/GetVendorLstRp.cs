using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetVendorLstRp : BaseListRp {
        [DataMember]
       public List<GetVendorLstResult> wLst { get; set; }
    }
}