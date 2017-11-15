using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockSalesDtlLstByItemRp : BaseListRp {
        [DataMember]
        public List<GetStockSalesDtlLstByItemResult> wLst { get; set; }
    }
}