using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetServiceCounterRt : BaseListRt
    {

        [DataMember]
        public List<SetServiceCounterResult> pLst { get; set; }
        

    }
}