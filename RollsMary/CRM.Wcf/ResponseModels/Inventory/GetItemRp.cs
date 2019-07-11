using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetItemRp : BaseListRp {
        [DataMember]
        public List<GetItemResult> wLst { get; set; }
    }
}