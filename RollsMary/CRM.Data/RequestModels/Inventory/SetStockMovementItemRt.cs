using CRM.Data.DataContext.InventoryDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class SetStockMovementItemRt : BaseRt {
        [DataMember]
        public List<GetStockMovementItemResult> pLst { get; set; }

        [DataMember]
        public string pIsUnitTest { get; set; }
    }
}