using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetSpecialSMSSetLstRp : BaseListRp {

        [DataMember]
        public List<GetSpecialSMSSetLstResult> wLst { get; set; }
    }
}