using CRM.Data.DataContext.InventoryDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class ActionInventoryStockMovementRt : BaseRt {
        [DataMember]
        public List<GetStockMovementResult> pLst { get; set; }

        [DataMember]
        public List<GetStockMovementDtlLstResult> pDtlLst { get; set; }

        [DataMember]
        public List<GetStockMovementItemLstResult> pItemLst { get; set; }

        [DataMember]
        public string pIsUnitTest { get; set; }
    }
}