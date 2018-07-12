using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class SetItemSerialRp : BaseListRp {
        [DataMember]
        public List<SetItemSerialResult> wLst { get; set; }
    }
}