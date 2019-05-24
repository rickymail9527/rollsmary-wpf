using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class SetServiceCounterContactRp : BaseListRp
    {

        [DataMember]
        public List<SetServiceCounterContactResult> wLst { get; set; }
    }
}