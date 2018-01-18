using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetItemSerialRp : BaseListRp {
        [DataMember]
        public List<GetItemSerialResult> wLst { get; set; }
    }
}