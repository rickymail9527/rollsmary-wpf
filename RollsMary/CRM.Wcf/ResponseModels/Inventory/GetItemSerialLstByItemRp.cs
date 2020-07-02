using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetItemSerialLstByItemRp : BaseRp {
        [DataMember]
        public List<GetItemSerialLstByItemResult> wLst { get; set; }
    }
}