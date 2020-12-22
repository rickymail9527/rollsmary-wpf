using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetUsrSMSTel_CountTelRp : BaseListRp {

        [DataMember]
        public List<GetUsrSMSTel_CountTelResult> wLst { get; set; }
    }
}