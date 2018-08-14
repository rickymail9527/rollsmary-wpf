using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetCompany_UserControlRp : BaseListRp {

        [DataMember]
        public List<GetCompany_UserControlResult> wLst { get; set; }
    }
}