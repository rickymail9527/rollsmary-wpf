using RollsMary.Data.DataContext.ForeignDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Foreign {

    [DataContract]
    public class SetForeignGameSiteDtlRt : BaseListRt {

        [DataMember]
        public List<GetForeignGameSiteDtl_ByRowIDResult> pData { get; set; }
    }
}