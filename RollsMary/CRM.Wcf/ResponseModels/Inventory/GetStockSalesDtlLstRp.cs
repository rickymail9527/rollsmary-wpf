using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetStockSalesDtlLstRp : BaseListRp {
        [DataMember]
        public List<GetStockSalesDtlLstResult> wLst { get; set; }
    }
}