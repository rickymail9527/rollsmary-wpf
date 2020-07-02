using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class SetItemRp : BaseRp {
        [DataMember]
        public List<SetItemResult> wLst { get; set; }
    }
}