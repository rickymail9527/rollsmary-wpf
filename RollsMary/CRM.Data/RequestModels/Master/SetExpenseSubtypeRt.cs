using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetExpenseSubtypeRt : BaseListRt
    {

        [DataMember]
        public List<SetExpenseSubtypeResult> pLst { get; set; }
        

    }
}