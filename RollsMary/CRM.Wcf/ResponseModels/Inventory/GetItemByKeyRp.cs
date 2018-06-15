using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetItemByKeyRp : BaseListRp {
        [DataMember]
        public List<GetItemByKeyResult> wLst { get; set; }
    }
}