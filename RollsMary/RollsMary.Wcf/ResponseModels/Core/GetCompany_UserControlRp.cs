using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetCompany_UserControlRp : BaseListRp {

        [DataMember]
        public List<GetCompany_UserControlResult> wLst { get; set; }
    }
}