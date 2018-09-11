using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetItemSerialLstByItemRp : BaseListRp {
        [DataMember]
       public List<GetItemSerialLstByItemResult> wLst { get; set; }
    }
}