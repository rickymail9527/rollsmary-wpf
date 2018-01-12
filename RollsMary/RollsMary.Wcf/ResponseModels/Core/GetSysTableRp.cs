using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetSysTableRp : BaseListRp {

        [DataMember]
        public List<GetSysTableResult> mSysTableLst { get; set; }
    }
}