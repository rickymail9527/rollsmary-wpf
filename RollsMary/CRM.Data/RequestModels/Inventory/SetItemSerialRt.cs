using CRM.Data.DataContext.InventoryDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class SetItemSerialRt : BaseRt {
        [DataMember]
        public List<GetItemSerialResult> pLst { get; set; }
    }
}