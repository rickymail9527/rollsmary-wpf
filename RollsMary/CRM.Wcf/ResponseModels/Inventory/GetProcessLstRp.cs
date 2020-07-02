using CRM.Data.DataContext.InventoryDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Inventory {
    [DataContract]
    public class GetProcessLstRp : BaseRp {
        [DataMember]
        public List<GetProcessLst_InventoryResult> wLst { get; set; }
    }
}