using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class SetStockSalesDtlRp : BaseRp {
        [DataMember]
        public List<SetStockSalesDtlResult> wLst { get; set; }
    }
}