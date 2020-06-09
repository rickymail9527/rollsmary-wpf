using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetExpenseSubtypeRp : BaseRp {
        [DataMember]
        public List<SetExpenseSubtypeResult> wLst { get; set; }
    }
}