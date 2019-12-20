using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetDepartmentRp : BaseListRp {

        [DataMember]
        public List<GetDepartmentResult> mDepartmentLst { get; set; }
    }
}