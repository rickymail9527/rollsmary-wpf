using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetExpenseTypeRp : BaseRp {
        [DataMember]
        public List<SetExpenseTypeResult> wLst { get; set; }
    }
}