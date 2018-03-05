using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class SetItemCategoryRp : BaseListRp {
        [DataMember]
        public List<SetItemCategoryResult> wLst { get; set; }
    }
}