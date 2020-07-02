using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetItemRp : BaseRp {
        [DataMember]
        public List<GetItemResult> wLst { get; set; }
    }
}