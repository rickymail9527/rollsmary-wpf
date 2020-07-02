using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetUsers_ByDeptRp : BaseRp {
        [DataMember]
        public List<GetUsers_ByDeptResult> wLst { get; set; }
    }
}