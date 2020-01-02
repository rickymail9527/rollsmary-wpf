using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {
    public class GetSMSDisplayTypeListRp : BaseRp {

        [DataMember]
        public Dictionary<string, List<GetSMSDisplayTypeListResult>> wResult { get; set; }
    }
}