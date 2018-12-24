using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class SetExpenseTypeRp : BaseListRp
    {

        [DataMember]
        public List<SetExpenseTypeResult> wLst { get; set; }
    }
}