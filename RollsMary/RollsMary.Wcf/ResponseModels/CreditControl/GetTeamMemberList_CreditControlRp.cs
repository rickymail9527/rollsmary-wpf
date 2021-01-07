using RollsMary.Data.DataContext.CreditControlContext;
using System.Runtime.Serialization;
using System.Collections.Generic;


namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetTeamMemberList_CreditControlRp : BaseListRp {

    [DataMember]
    public List<GetTeamMemberList_CreditControlResult> wLst { get; set; }
    }

}

