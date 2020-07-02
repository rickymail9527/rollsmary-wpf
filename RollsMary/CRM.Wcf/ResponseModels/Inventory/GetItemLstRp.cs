using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetItemLstRp : BaseRp {
        [DataMember]
        public List<GetItemLstResult> wLst { get; set; }
    }
}