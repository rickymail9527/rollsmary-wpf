using CRM.Data.DataContext.InventoryDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class SetStockSalesItemRt : BaseRt {
        [DataMember]
        public List<GetStockSalesItemResult> pLst { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pIsUnitTest { get; set; }

    }
}