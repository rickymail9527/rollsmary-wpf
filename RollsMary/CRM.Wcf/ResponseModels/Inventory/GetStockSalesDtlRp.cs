using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockSalesDtlRp : BaseListRp {
        [DataMember]
        public List<GetStockSalesDtlResult> wLst { get; set; }
    }
}