using CRM.Data.DataContext.InventoryDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class SetItemCategoryRt : BaseRt {
        [DataMember]
        public List<GetItemCategoryResult> pLst { get; set; }
    }
}