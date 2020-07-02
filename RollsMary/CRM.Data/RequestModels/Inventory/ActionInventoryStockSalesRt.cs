using CRM.Data.DataContext.InventoryDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class ActionInventoryStockSalesRt : BaseRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public List<GetStockSalesResult> pLst { get; set; }

        [DataMember]
        public List<GetStockSalesDtlLstResult> pDtlLst { get; set; }

        [DataMember]
        public List<GetStockSalesItemLstResult> pItemLst { get; set; }

        [DataMember]
        public string pIsUnitTest { get; set; }
    }
}