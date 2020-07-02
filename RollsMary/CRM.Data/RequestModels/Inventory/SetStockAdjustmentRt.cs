using CRM.Data.DataContext.InventoryDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class SetStockAdjustmentRt : BaseRt {
        [DataMember]
        public List<GetStockAdjustmentResult> pLst { get; set; }
    }
}