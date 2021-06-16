using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetDepartmentTeamRt : BaseListRt
    {

        [DataMember]
        public List<SetDepartmentTeamResult> pLst { get; set; }
        

    }
}