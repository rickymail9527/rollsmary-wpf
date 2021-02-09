using RollsMary.Data.DataContext.SUNERP.MasterContext;
using System.Runtime.Serialization;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class SetExcludeUserRp : SetBaseRp {
        [DataMember]
        public List<SetExcludeUserResult> wData { get; set; }

    }
}