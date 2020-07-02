using CRM.Data.DataContext.InventoryDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class SetStockSalesRt : BaseRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public List<GetStockSalesResult> pLst { get; set; }
    }
}