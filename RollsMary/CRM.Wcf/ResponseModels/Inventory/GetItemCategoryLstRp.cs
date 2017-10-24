using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetItemCategoryLstRp : BaseListRp {
        [DataMember]
       public List<GetItemCategoryLstResult> wLst { get; set; }
    }
}