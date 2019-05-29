using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class SetStockAdjustmentItemRt : BaseListRt {
        [DataMember]
        public List<GetStockAdjustmentItemResult> pLst { get; set; }

        [DataMember]
        public string pIsUnitTest { get; set; }
    }
}