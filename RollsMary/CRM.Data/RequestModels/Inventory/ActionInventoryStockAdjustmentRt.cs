using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class ActionInventoryStockAdjustmentRt : BaseListRt {
        [DataMember]
        public List<GetStockAdjustmentResult> pLst { get; set; }

        [DataMember]
        public List<GetStockAdjustmentDtlLstResult> pDtlLst { get; set; }

        [DataMember]
        public List<GetStockAdjustmentItemLstResult> pItemLst { get; set; }

        [DataMember]
        public string pIsUnitTest { get; set; }

    }
}