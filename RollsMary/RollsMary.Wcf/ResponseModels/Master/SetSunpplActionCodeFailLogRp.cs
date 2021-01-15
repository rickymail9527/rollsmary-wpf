using RollsMary.Data.DataContext.SUNERP.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class SetSunpplActionCodeFailLogRp : SetBaseRp {
        [DataMember]
        public List<SetSunpplActionCodeFailLogResult> wResult { get; set; }

    }
}