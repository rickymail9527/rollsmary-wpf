using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetUser_UserControlRp : BaseListRp {
        [DataMember]
        public List<GetUser_UserControlResult> wLst { get; set; }
    }
}