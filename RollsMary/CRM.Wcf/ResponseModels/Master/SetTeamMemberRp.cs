using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class SetTeamMemberRp : BaseListRp {

        [DataMember]
        public List<SetTeamMemberResult> wLst { get; set; }
    }
}