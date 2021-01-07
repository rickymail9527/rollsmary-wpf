using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class SetStockSalesDtlRp : BaseListRp {
        [DataMember]
        public List<SetStockSalesDtlResult> wLst { get; set; }
    }
}