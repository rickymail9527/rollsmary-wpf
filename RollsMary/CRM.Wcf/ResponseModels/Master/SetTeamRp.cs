using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class SetTeamRp : BaseListRp {

        [DataMember]
        public List<SetTeamResult> wLst { get; set; }
    }
}