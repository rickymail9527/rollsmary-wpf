using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class SetServiceCounterRp : BaseListRp
    {

        [DataMember]
        public List<SetServiceCounterResult> wLst { get; set; }
    }
}