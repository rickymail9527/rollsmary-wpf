using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class SetStockMovementItemRt : BaseListRt {
        [DataMember]
        public List<GetStockMovementItemResult> pLst { get; set; }

        [DataMember]
        public string pIsUnitTest { get; set; }

    }
}