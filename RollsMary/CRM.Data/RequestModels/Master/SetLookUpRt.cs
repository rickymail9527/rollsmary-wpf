using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetLookUpRt : BaseListRt
    {

        [DataMember]
        public List<SetLookUpResult> pLst { get; set; }
        

    }
}