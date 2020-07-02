using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class SetVendorRp : BaseRp {
        [DataMember]
        public List<SetVendorResult> wLst { get; set; }
    }
}