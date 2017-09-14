using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetExpenseTypeRt : BaseListRt
    {

        [DataMember]
        public List<SetExpenseTypeResult> pLst { get; set; }
        

    }
}