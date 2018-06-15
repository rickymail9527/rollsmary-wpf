using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class SetItemRt : BaseListRt {
        [DataMember]
        public List<GetItemResult> pLst { get; set; }

    }
}