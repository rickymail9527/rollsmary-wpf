using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetDepartment_ByRowIDRp : BaseListRp {

        [DataMember]
        public GetDepartment_ByRowIDResult wData { get; set; }
    }
}