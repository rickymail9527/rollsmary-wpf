using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {

    [DataContract]
    public class SetRemarkRt : BaseListRt {

        [DataMember]
        public List<GetRemark_PLACEResult> pLst { get; set; }
    }
}