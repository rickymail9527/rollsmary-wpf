using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class SetServiceCounterGPSRt : BaseListRt {

        [DataMember]
        public List<SetServiceCounterGPSResult> pLst { get; set; }

    }
}