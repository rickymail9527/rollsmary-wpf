using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetTeamList_BaseRp : BaseListRp {
        [DataMember]
        public List<GetTeamList_BaseResult> wLst { get; set; }
    }
}