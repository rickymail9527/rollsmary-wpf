using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetTeamRt: BaseListRt {

        [DataMember]
        public List<SetTeamResult> pLst { get; set; }
        

    }
}