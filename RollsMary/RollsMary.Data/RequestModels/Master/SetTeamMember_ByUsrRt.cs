using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {
    [DataContract]
    public class SetTeamMember_ByUsrRt : BaseListRt {

        [DataMember]
        public List<GetTeamLst_ByUsrResult> pLst { get; set; }

        [DataMember]
        public long pUsrRID { get; set; }

    }

}