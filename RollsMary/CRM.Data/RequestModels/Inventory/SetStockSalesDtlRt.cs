using CRM.Data.DataContext.InventoryDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class SetStockSalesDtlRt : BaseRt {
        [DataMember]
        public List<GetStockSalesDtlResult> pLst { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pIsUnitTest { get; set; }
    }
}