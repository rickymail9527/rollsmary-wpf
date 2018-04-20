using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class SetItemSerialRt : BaseListRt {
        [DataMember]
        public List<GetItemSerialResult> pLst { get; set; }

    }
}