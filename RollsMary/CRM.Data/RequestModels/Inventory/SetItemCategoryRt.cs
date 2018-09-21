using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class SetItemCategoryRt : BaseListRt {
        [DataMember]
        public List<GetItemCategoryResult> pLst { get; set; }

    }
}