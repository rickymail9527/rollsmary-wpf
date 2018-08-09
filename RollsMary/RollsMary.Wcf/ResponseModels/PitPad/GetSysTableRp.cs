using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetSysTableRp : BaseListRp {

        [DataMember]
        public List<GetSysTableResult> mSysTableLst { get; set; }
    }
}