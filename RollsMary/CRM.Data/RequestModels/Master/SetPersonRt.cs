using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetPersonRt : BaseListRt
    {

        [DataMember]
        public List<SetPersonResult> pLst { get; set; }
        

    }
}