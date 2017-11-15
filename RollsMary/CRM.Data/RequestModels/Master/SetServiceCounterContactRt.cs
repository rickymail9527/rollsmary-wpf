using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetServiceCounterContactRt : BaseListRt
    {

        [DataMember]
        public List<SetServiceCounterContactResult> pLst { get; set; }
        

    }
}